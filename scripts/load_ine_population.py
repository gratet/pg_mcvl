#!/usr/bin/env python3
import argparse
import datetime as dt
import json
import os
import sys

import psycopg2
import requests


INE_DPOP_TABLE_ID = "29005"


def parse_args():
    current_year = dt.date.today().year
    parser = argparse.ArgumentParser(
        description="Load annual INE municipal population into geo.population_year"
    )
    parser.add_argument(
        "--start-year",
        type=int,
        default=2004,
        help="First year to keep from the INE DPOP series",
    )
    parser.add_argument(
        "--end-year",
        type=int,
        default=current_year,
        help="Last year to keep from the INE DPOP series",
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
    parser.add_argument(
        "--source-name",
        default="INE DPOP",
        help="Source name recorded in geo.population_year",
    )
    return parser.parse_args()


def metadata_by_variable(item):
    return {entry.get("T3_Variable"): entry for entry in item.get("MetaData", [])}


def main():
    args = parse_args()

    if args.end_year < args.start_year:
        raise SystemExit("end-year must be greater than or equal to start-year")

    current_year = dt.date.today().year
    years_requested = max(1, current_year - args.start_year + 1)
    url = (
        f"https://servicios.ine.es/wstempus/js/ES/DATOS_TABLA/{INE_DPOP_TABLE_ID}"
        f"?nult={years_requested}&tip=AM"
    )

    response = requests.get(url, timeout=240)
    response.raise_for_status()
    payload = json.loads(response.text)

    rows = []
    seen = set()

    for item in payload:
        meta = metadata_by_variable(item)

        municipality = meta.get("Municipios")
        sex = meta.get("Sexo")
        size = meta.get("Tamaño de los municipios")

        if municipality is None or sex is None or size is None:
            continue

        if sex.get("Codigo") != "0":
            continue

        if size.get("Codigo") != "0":
            continue

        municipality_code = municipality.get("Codigo")
        municipality_name = municipality.get("Nombre")

        if municipality_code is None or municipality_name is None:
            continue

        for obs in item.get("Data", []):
            year = obs.get("Anyo")
            value = obs.get("Valor")

            if year is None or value is None:
                continue

            year = int(year)
            if year < args.start_year or year > args.end_year:
                continue

            key = (year, municipality_code)
            if key in seen:
                continue

            seen.add(key)
            rows.append(
                (
                    year,
                    municipality_code,
                    municipality_code[:2],
                    municipality_name,
                    int(round(float(value))),
                    args.source_name,
                    f"{INE_DPOP_TABLE_ID}:{year}",
                )
            )

    if not rows:
        raise SystemExit("No INE population rows were extracted from the API response")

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
            cur.execute(
                "DELETE FROM geo.population_year WHERE year BETWEEN %s AND %s",
                (args.start_year, args.end_year),
            )
            cur.executemany(
                """
                INSERT INTO geo.population_year (
                    year,
                    municipality_code,
                    province_code,
                    municipality_name,
                    population,
                    source_name,
                    source_identifier
                )
                VALUES (%s, %s, %s, %s, %s, %s, %s)
                ON CONFLICT (year, municipality_code) DO UPDATE
                SET
                    province_code = EXCLUDED.province_code,
                    municipality_name = EXCLUDED.municipality_name,
                    population = EXCLUDED.population,
                    source_name = EXCLUDED.source_name,
                    source_identifier = EXCLUDED.source_identifier
                """,
                rows,
            )

        conn.commit()
        print(
            f"Loaded {len(rows)} municipal population rows for {args.start_year}-{args.end_year}"
        )
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)
