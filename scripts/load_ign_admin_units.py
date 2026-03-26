#!/usr/bin/env python3
import argparse
import datetime as dt
import html
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

import psycopg2
import requests


CNIG_CATALOG_URL = (
    "https://centrodedescargas.cnig.es/CentroDescargas/"
    "limites-municipales-provinciales-autonomicos"
)
CNIG_DIRECT_TEMPLATE = (
    "https://centrodedescargas.cnig.es/CentroDescargas/descargaDir?secDescDirLA={sec}"
)
CNIG_NAMESPACE = "ES.IGN.BDLJE"

MUNICIPAL_SHP_MEMBERS = [
    (
        "SHP_ETRS89/recintos_municipales_inspire_peninbal_etrs89/"
        "recintos_municipales_inspire_peninbal_etrs89.shp",
        "recintos_municipales_inspire_peninbal_etrs89",
    ),
    (
        "SHP_REGCAN95/recintos_municipales_inspire_canarias_regcan95/"
        "recintos_municipales_inspire_canarias_regcan95.shp",
        "recintos_municipales_inspire_canarias_regcan95",
    ),
]


def parse_args():
    parser = argparse.ArgumentParser(
        description=(
            "Load current IGN/CNIG municipal polygons from the bulk BDLJE ZIP "
            "into geo.admin_unit_source_import"
        )
    )
    parser.add_argument(
        "--snapshot-date",
        default=None,
        help=(
            "Snapshot date recorded in geo.admin_unit_source_import (YYYY-MM-DD). "
            "If omitted and the file is downloaded from CNIG, the catalog date is used."
        ),
    )
    parser.add_argument(
        "--zip-path",
        default=None,
        help="Use an already downloaded CNIG ZIP instead of fetching it",
    )
    parser.add_argument(
        "--download-url",
        default=None,
        help="Override the direct CNIG ZIP download URL",
    )
    parser.add_argument(
        "--catalog-url",
        default=CNIG_CATALOG_URL,
        help="CNIG catalog page used to discover the latest SHAPE download",
    )
    parser.add_argument(
        "--boundary-source",
        default="IGN/CNIG BDLJE municipal polygons current snapshot",
        help="Source name recorded in geo.admin_unit_version",
    )
    parser.add_argument(
        "--host",
        default=os.environ.get("PGHOST", "localhost"),
        help="PostgreSQL host",
    )
    parser.add_argument(
        "--port",
        default=os.environ.get("PGPORT", "5432"),
        help="PostgreSQL port",
    )
    parser.add_argument(
        "--dbname",
        default=os.environ.get("POSTGRES_DB", "mcvl"),
        help="Database name",
    )
    parser.add_argument(
        "--user",
        default=os.environ.get("POSTGRES_USER", "user"),
        help="Database user",
    )
    parser.add_argument(
        "--password",
        default=os.environ.get("POSTGRES_PASSWORD", "user"),
        help="Database password",
    )
    return parser.parse_args()


def parse_catalog_for_latest_shape(catalog_url):
    response = requests.get(catalog_url, timeout=120)
    response.raise_for_status()
    page = response.text

    row_pattern = re.compile(r"<tr class=\"fontSize08em row100\">(.*?)</tr>", re.S)
    sec_pattern = re.compile(r"id=\"linkDescDir_([0-9]+)\"")
    date_pattern = re.compile(r"([0-9]{2}/[0-9]{2}/[0-9]{4})")

    candidates = []
    for row_html in row_pattern.findall(page):
        row_text = html.unescape(re.sub(r"\s+", " ", row_html))

        if "Límites y Unidades Administrativas" not in row_text:
            continue

        if "SHAPE" not in row_text:
            continue

        sec_match = sec_pattern.search(row_html)
        if sec_match is None:
            continue

        date_match = date_pattern.search(row_text)
        if date_match is None:
            continue

        snapshot_date = dt.datetime.strptime(date_match.group(1), "%d/%m/%Y").date()
        sec = sec_match.group(1)
        candidates.append((snapshot_date, sec))

    if not candidates:
        raise RuntimeError("Could not discover a SHAPE download entry in the CNIG catalog page")

    candidates.sort(reverse=True)
    snapshot_date, sec = candidates[0]
    return {
        "sec": sec,
        "snapshot_date": snapshot_date,
        "download_url": CNIG_DIRECT_TEMPLATE.format(sec=sec),
    }


def download_file(url, destination):
    with requests.get(url, stream=True, timeout=300) as response:
        response.raise_for_status()
        with open(destination, "wb") as handle:
            for chunk in response.iter_content(chunk_size=1024 * 1024):
                if chunk:
                    handle.write(chunk)


def extract_required_members(zip_path, extract_dir):
    extracted = []
    with zipfile.ZipFile(zip_path) as archive:
        names = set(archive.namelist())

        for shp_member, layer_name in MUNICIPAL_SHP_MEMBERS:
            member_dir = shp_member.rsplit("/", 1)[0]
            expected_prefix = member_dir + "/"
            if shp_member not in names:
                raise RuntimeError(f"Expected shapefile member not found in ZIP: {shp_member}")

            related = [name for name in archive.namelist() if name.startswith(expected_prefix)]
            archive.extractall(path=extract_dir, members=related)
            extracted.append(
                {
                    "path": os.path.join(extract_dir, shp_member),
                    "layer_name": layer_name,
                }
            )

    return extracted


def run_ogr_import(pg_dsn, shapefile_path, layer_name):
    ogr_sql = (
        'SELECT '
        'INSPIREID AS source_gml_id, '
        'CAST(NATCODE AS character(32)) AS source_national_code, '
        'CAST(NATCODE AS character(32)) AS source_local_id, '
        f"'{CNIG_NAMESPACE}' AS source_namespace, "
        'NAMEUNIT AS source_name '
        f'FROM {layer_name}'
    )

    cmd = [
        "ogr2ogr",
        "-f",
        "PostgreSQL",
        pg_dsn,
        shapefile_path,
        "-append",
        "-nln",
        "admin_unit_source_import",
        "-nlt",
        "PROMOTE_TO_MULTI",
        "-t_srs",
        "EPSG:4258",
        "-dialect",
        "OGRSQL",
        "-sql",
        ogr_sql,
    ]
    subprocess.run(cmd, check=True)


def determine_snapshot_date(args, discovered_snapshot_date):
    if args.snapshot_date is not None:
        return dt.date.fromisoformat(args.snapshot_date)

    if discovered_snapshot_date is not None:
        return discovered_snapshot_date

    return dt.date.today()


def main():
    args = parse_args()

    if shutil.which("ogr2ogr") is None:
        raise SystemExit("ogr2ogr is required but was not found in PATH")

    discovered = None

    with tempfile.TemporaryDirectory(prefix="pg_mcvl_cnig_") as tmpdir:
        if args.zip_path is not None:
            zip_path = pathlib.Path(args.zip_path).expanduser().resolve()
            if not zip_path.exists():
                raise SystemExit(f"ZIP file not found: {zip_path}")
        else:
            if args.download_url is not None:
                download_url = args.download_url
            else:
                discovered = parse_catalog_for_latest_shape(args.catalog_url)
                download_url = discovered["download_url"]

            zip_path = pathlib.Path(tmpdir) / "lineas_limite.zip"
            download_file(download_url, zip_path)

        snapshot_date = determine_snapshot_date(
            args,
            discovered["snapshot_date"] if discovered is not None else None,
        )

        shapefiles = extract_required_members(str(zip_path), tmpdir)

        conn = psycopg2.connect(
            host=args.host,
            port=args.port,
            dbname=args.dbname,
            user=args.user,
            password=args.password,
        )
        conn.autocommit = False

        try:
            with conn.cursor() as cur:
                cur.execute("TRUNCATE TABLE geo.admin_unit_source_import")
            conn.commit()

            pg_dsn = (
                f"PG:host={args.host} port={args.port} dbname={args.dbname} "
                f"user={args.user} password={args.password} active_schema=geo"
            )

            for shapefile in shapefiles:
                run_ogr_import(pg_dsn, shapefile["path"], shapefile["layer_name"])

            with conn.cursor() as cur:
                cur.execute(
                    "UPDATE geo.admin_unit_source_import SET source_snapshot_date = %s",
                    (snapshot_date.isoformat(),),
                )
                cur.execute(
                    "SELECT geo.ingest_admin_unit_source_import(%s)",
                    (args.boundary_source,),
                )
                cur.execute("SELECT COUNT(*) FROM geo.admin_unit_source_import")
                imported = cur.fetchone()[0]
                cur.execute(
                    "SELECT COUNT(*) FROM geo.admin_unit_version WHERE unit_level = 'municipality'"
                )
                municipalities = cur.fetchone()[0]
                cur.execute(
                    "SELECT COUNT(*) FROM geo.admin_unit_version WHERE unit_level = 'province'"
                )
                provinces = cur.fetchone()[0]

            conn.commit()
        except Exception:
            conn.rollback()
            raise
        finally:
            conn.close()

    print(f"Imported {imported} administrative-unit source features")
    print(f"Available municipality geometry versions: {municipalities}")
    print(f"Available province geometry versions: {provinces}")
    print(f"Snapshot date recorded: {snapshot_date.isoformat()}")
    if discovered is not None:
        print(f"CNIG catalog entry: {discovered['sec']}")
        print(f"CNIG download URL: {discovered['download_url']}")
    elif args.download_url is not None:
        print(f"CNIG download URL: {args.download_url}")
    else:
        print(f"ZIP source: {args.zip_path}")


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)
