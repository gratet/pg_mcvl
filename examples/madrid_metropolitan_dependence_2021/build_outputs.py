#!/usr/bin/env python3
import argparse
import json
import math
import os
from pathlib import Path

import matplotlib.colors as mcolors
import matplotlib.pyplot as plt
from matplotlib.patches import Patch, PathPatch
from matplotlib.path import Path as MplPath
import pandas as pd
import psycopg2
import requests


ROOT_DIR = Path(__file__).resolve().parents[2]
EXAMPLE_DIR = Path(__file__).resolve().parent
SQL_DIR = EXAMPLE_DIR / "sql"
SQL_FILES = [
    SQL_DIR / "madrid_city_employment_residence_2021.sql",
    SQL_DIR / "madrid_population_reference_2022.sql",
]
DEFAULT_OUTPUT_DIR = ROOT_DIR / "sandbox" / "example_outputs" / "madrid_metropolitan_dependence_2021"
OUTPUT_STEM = "madrid_metropolitan_dependence_2021"

DEPENDENCE_QUERY = """
SELECT
    mcvl_code,
    label,
    area_kind,
    sample_residents_total,
    sample_employed_residents,
    sample_workers_in_madrid_city,
    share_workers_in_madrid_city_among_employed,
    share_workers_in_madrid_city_among_all_residents,
    ST_AsGeoJSON(geom) AS geom_geojson,
    ST_X(ST_PointOnSurface(geom)) AS label_x,
    ST_Y(ST_PointOnSurface(geom)) AS label_y
FROM madrid_city_employment_residence_2021
ORDER BY sample_workers_in_madrid_city DESC, label;
"""

POPULATION_QUERY = """
SELECT
    mcvl_code,
    label,
    area_kind,
    reference_population,
    ST_AsGeoJSON(geom) AS geom_geojson,
    ST_X(ST_PointOnSurface(geom)) AS label_x,
    ST_Y(ST_PointOnSurface(geom)) AS label_y
FROM madrid_population_reference_2022
ORDER BY reference_population DESC, label;
"""

PROVINCE_OUTLINE_QUERY = """
SELECT
    province_code,
    name AS label,
    ST_AsGeoJSON(ST_Transform(geom, 4326)) AS geom_geojson
FROM geo.admin_unit_latest
WHERE unit_level = 'province'
  AND province_code = '28';
"""

SPAIN_CONTEXT_QUERY = """
SELECT
    province_code,
    name AS label,
    ST_AsGeoJSON(ST_Transform(geom, 4326)) AS geom_geojson
FROM geo.admin_unit_latest
WHERE unit_level = 'province';
"""

CONTEXT_COUNTRIES_URL = "https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_50m_admin_0_countries.geojson"
CONTEXT_BBOX = (-11.5, 31.8, 6.8, 49.2)

NUCLEI_QUERY = """
SELECT
    p.municipality_code,
    p.municipality_name,
    p.population,
    ST_X(ST_PointOnSurface(ST_Transform(g.geom, 4326))) AS x,
    ST_Y(ST_PointOnSurface(ST_Transform(g.geom, 4326))) AS y
FROM geo.population_year p
JOIN geo.admin_unit_latest g
    ON g.unit_level = 'municipality'
   AND g.municipality_code = p.municipality_code
WHERE p.year = 2022
  AND p.province_code = '28'
  AND p.population >= 70000
ORDER BY p.population DESC, p.municipality_name;
"""

AGGREGATED_MUNICIPALITIES_QUERY = """
SELECT
    r.municipality_code,
    r.municipality_name AS label,
    ST_AsGeoJSON(ST_Transform(g.geom, 4326)) AS geom_geojson
FROM geo.mcvl_municipality_resolution_year r
JOIN geo.admin_unit_latest g
    ON g.unit_level = 'municipality'
   AND g.municipality_code = r.municipality_code
WHERE r.dataset = 2021
  AND r.province_code = '28'
  AND NOT r.is_disclosed;
"""

LABEL_SPECS = {
    "Madrid": {"xytext": None, "ha": "center", "fontsize": 9.2, "fontweight": "bold", "inline": True},
    "San Sebastián de los Reyes": {"xytext": (-3.42, 40.79), "ha": "left"},
    "Tres Cantos": {"xytext": (-3.72, 40.82), "ha": "center"},
    "Colmenar Viejo": {"xytext": (-4.03, 40.83), "ha": "right"},
    "Collado Villalba": {"xytext": (-4.22, 40.71), "ha": "right"},
    "Alcalá de Henares": {"xytext": (-3.15, 40.60), "ha": "left"},
    "Torrejón de Ardoz": {"xytext": (-3.14, 40.49), "ha": "left"},
    "Rivas-Vaciamadrid": {"xytext": (-3.18, 40.28), "ha": "left"},
    "Arganda del Rey": {"xytext": (-3.20, 40.17), "ha": "left"},
    "Coslada": {"xytext": (-3.22, 40.38), "ha": "left"},
    "Alcobendas": {"xytext": (-3.42, 40.72), "ha": "left"},
    "Las Rozas de Madrid": {"xytext": (-4.21, 40.60), "ha": "right"},
    "Majadahonda": {"xytext": (-4.21, 40.53), "ha": "right"},
    "Pozuelo de Alarcón": {"xytext": (-4.21, 40.46), "ha": "right"},
    "Boadilla del Monte": {"xytext": (-4.21, 40.39), "ha": "right"},
    "Alcorcón": {"xytext": (-4.21, 40.33), "ha": "right"},
    "Móstoles": {"xytext": (-4.21, 40.27), "ha": "right"},
    "Fuenlabrada": {"xytext": (-4.21, 40.20), "ha": "right"},
    "Leganés": {"xytext": (-3.92, 40.10), "ha": "center"},
    "Getafe": {"xytext": (-3.69, 40.07), "ha": "center"},
    "Parla": {"xytext": (-3.99, 40.12), "ha": "right"},
    "Pinto": {"xytext": (-3.56, 40.12), "ha": "left"},
    "Valdemoro": {"xytext": (-3.54, 40.06), "ha": "left"},
    "Aranjuez": {"xytext": (-3.43, 39.99), "ha": "left"},
    "Resto de Madrid": {
        "xytext": (-3.88, 40.98),
        "ha": "center",
        "text": "Grouped municipalities under\n40,000 inhabitants\n(MCVL 28000)",
        "fontsize": 7.0,
    },
}

POPULATION_LABEL_SPECS = {
    "Madrid": {"xytext": None, "ha": "center", "text": "Madrid\n3.28M", "inline": True},
    "Resto de Madrid": {"xytext": (-3.92, 40.90), "ha": "center", "text": "Grouped municipalities under\n40,000 inhabitants\n0.95M", "fontsize": 7.0},
}

DEPENDENCE_BINS = [0.35, 0.45, 0.50, 0.55, 0.60, 0.761]
DEPENDENCE_COLORS = ["#f4f6b2", "#b7dfb1", "#79c9c7", "#3d9fc3", "#1c2a69"]

POPULATION_BINS = [0, 50000, 100000, 250000, 500000, 1000000, float("inf")]
POPULATION_COLORS = ["#f1efe8", "#ddd5c6", "#c6b59f", "#a98f74", "#88674f", "#5d4435"]

PROVINCE_TO_CCAA = {
    "01": "Pais Vasco", "20": "Pais Vasco", "48": "Pais Vasco",
    "02": "Castilla-La Mancha", "13": "Castilla-La Mancha", "16": "Castilla-La Mancha", "19": "Castilla-La Mancha", "45": "Castilla-La Mancha",
    "03": "Comunidad Valenciana", "12": "Comunidad Valenciana", "46": "Comunidad Valenciana",
    "04": "Andalucia", "11": "Andalucia", "14": "Andalucia", "18": "Andalucia", "21": "Andalucia", "23": "Andalucia", "29": "Andalucia", "41": "Andalucia",
    "05": "Castilla y Leon", "09": "Castilla y Leon", "24": "Castilla y Leon", "34": "Castilla y Leon", "37": "Castilla y Leon", "40": "Castilla y Leon", "42": "Castilla y Leon", "47": "Castilla y Leon", "49": "Castilla y Leon",
    "06": "Extremadura", "10": "Extremadura",
    "07": "Illes Balears",
    "08": "Cataluna", "17": "Cataluna", "25": "Cataluna", "43": "Cataluna",
    "15": "Galicia", "27": "Galicia", "32": "Galicia", "36": "Galicia",
    "22": "Aragon", "44": "Aragon", "50": "Aragon",
    "26": "La Rioja",
    "28": "Comunidad de Madrid",
    "30": "Region de Murcia",
    "31": "Navarra",
    "33": "Asturias",
    "35": "Canarias", "38": "Canarias",
    "39": "Cantabria",
    "51": "Ceuta",
    "52": "Melilla",
}

CCAA_CONTEXT_COLORS = ["#d9dde3", "#cfd5de", "#e3e7ec", "#d5dbe4"]


def build_ccaa_context_query():
    rows = []
    for province_code, ccaa_name in sorted(PROVINCE_TO_CCAA.items()):
        ccaa_sql = ccaa_name.replace("'", "''")
        rows.append(f"('{province_code}', '{ccaa_sql}')")
    values_sql = ",\n            ".join(rows)
    return f"""
WITH mapping (province_code, ccaa_name) AS (
    VALUES
            {values_sql}
)
SELECT
    m.ccaa_name AS label,
    BOOL_OR(m.province_code = '28') AS is_madrid,
    ST_AsGeoJSON(ST_UnaryUnion(ST_Collect(ST_Transform(g.geom, 4326)))) AS geom_geojson
FROM geo.admin_unit_latest g
JOIN mapping m
    ON m.province_code = g.province_code
WHERE g.unit_level = 'province'
GROUP BY m.ccaa_name
ORDER BY m.ccaa_name;
"""


def parse_args():
    parser = argparse.ArgumentParser(
        description="Build the Madrid metropolitan dependence maps and markdown report"
    )
    parser.add_argument(
        "--build-view",
        action="store_true",
        help="Rebuild the example materialized views before generating outputs",
    )
    parser.add_argument(
        "--output-dir",
        default=str(DEFAULT_OUTPUT_DIR),
        help="Directory where the rendered map and report are written",
    )
    parser.add_argument("--host", default=os.environ.get("PGHOST", "localhost"))
    parser.add_argument("--port", default=os.environ.get("PGPORT", "5432"))
    parser.add_argument("--dbname", default=os.environ.get("POSTGRES_DB", "mcvl"))
    parser.add_argument("--user", default=os.environ.get("POSTGRES_USER", "user"))
    parser.add_argument("--password", default=os.environ.get("POSTGRES_PASSWORD", "user"))
    return parser.parse_args()


def connect(args):
    return psycopg2.connect(
        host=args.host,
        port=args.port,
        dbname=args.dbname,
        user=args.user,
        password=args.password,
    )


def rebuild_views(conn):
    with conn.cursor() as cur:
        for sql_file in SQL_FILES:
            cur.execute(sql_file.read_text(encoding="utf-8"))
    conn.commit()


def fetch_rows(conn, query):
    with conn.cursor() as cur:
        cur.execute(query)
        cols = [desc[0] for desc in cur.description]
        return [dict(zip(cols, row)) for row in cur.fetchall()]


def geometry_to_path(geometry):
    vertices = []
    codes = []

    if geometry["type"] == "Polygon":
        polygons = [geometry["coordinates"]]
    elif geometry["type"] == "MultiPolygon":
        polygons = geometry["coordinates"]
    else:
        raise ValueError(f"Unsupported geometry type: {geometry['type']}")

    bounds = [math.inf, math.inf, -math.inf, -math.inf]

    for polygon in polygons:
        for ring in polygon:
            ring_points = [(float(x), float(y)) for x, y in ring]
            if ring_points[0] != ring_points[-1]:
                ring_points.append(ring_points[0])

            for x, y in ring_points:
                bounds[0] = min(bounds[0], x)
                bounds[1] = min(bounds[1], y)
                bounds[2] = max(bounds[2], x)
                bounds[3] = max(bounds[3], y)

            codes.extend([MplPath.MOVETO] + [MplPath.LINETO] * (len(ring_points) - 2) + [MplPath.CLOSEPOLY])
            vertices.extend(ring_points)

    return MplPath(vertices, codes), tuple(bounds)


def rows_to_dataframe(rows):
    records = []
    global_bounds = [math.inf, math.inf, -math.inf, -math.inf]

    for row in rows:
        geometry = json.loads(row["geom_geojson"])
        path, bounds = geometry_to_path(geometry)
        global_bounds[0] = min(global_bounds[0], bounds[0])
        global_bounds[1] = min(global_bounds[1], bounds[1])
        global_bounds[2] = max(global_bounds[2], bounds[2])
        global_bounds[3] = max(global_bounds[3], bounds[3])

        record = dict(row)
        record["path"] = path
        record.pop("geom_geojson", None)
        records.append(record)

    return pd.DataFrame.from_records(records), tuple(global_bounds)


def geometry_bbox(geometry):
    coords = []
    if geometry["type"] == "Polygon":
        polygons = [geometry["coordinates"]]
    elif geometry["type"] == "MultiPolygon":
        polygons = geometry["coordinates"]
    else:
        return None

    for polygon in polygons:
        for ring in polygon:
            coords.extend(ring)

    xs = [point[0] for point in coords]
    ys = [point[1] for point in coords]
    return min(xs), min(ys), max(xs), max(ys)


def bbox_intersects(a, b):
    return not (a[2] < b[0] or a[0] > b[2] or a[3] < b[1] or a[1] > b[3])


def filter_geometry_to_bbox(geometry, bbox):
    if geometry["type"] == "Polygon":
        polygons = [geometry["coordinates"]]
    elif geometry["type"] == "MultiPolygon":
        polygons = geometry["coordinates"]
    else:
        return None

    kept = []
    for polygon in polygons:
        poly_geom = {"type": "Polygon", "coordinates": polygon}
        poly_bbox = geometry_bbox(poly_geom)
        if poly_bbox and bbox_intersects(poly_bbox, bbox):
            kept.append(polygon)

    if not kept:
        return None

    return {"type": "MultiPolygon", "coordinates": kept}


def fetch_country_context_rows():
    response = requests.get(CONTEXT_COUNTRIES_URL, timeout=120)
    response.raise_for_status()
    payload = response.json()
    rows = []
    for feature in payload["features"]:
        iso3 = feature["properties"].get("ADM0_A3") or feature["properties"].get("ISO_A3")
        if iso3 not in {"ESP", "PRT", "FRA", "MAR", "DZA", "ITA"}:
            continue
        geometry = filter_geometry_to_bbox(feature["geometry"], CONTEXT_BBOX)
        if geometry is None:
            continue
        rows.append(
            {
                "label": feature["properties"].get("NAME_EN") or feature["properties"].get("ADMIN") or feature["properties"].get("name"),
                "iso3": iso3,
                "geom_geojson": json.dumps(geometry),
            }
        )
    return rows


def classify_value(value, bins, colors):
    for idx in range(len(colors)):
        lower = bins[idx]
        upper = bins[idx + 1]
        if idx == len(colors) - 1:
            if value >= lower and value <= upper:
                return colors[idx], idx
        elif lower <= value < upper:
            return colors[idx], idx
    return colors[-1], len(colors) - 1


def format_interval_labels(bins, as_percent=False):
    labels = []
    for idx in range(len(bins) - 1):
        lower = bins[idx]
        upper = bins[idx + 1]
        if math.isinf(upper):
            labels.append(f">= {format_number(lower, as_percent)}")
        else:
            labels.append(f"{format_number(lower, as_percent)} - {format_number(upper, as_percent)}")
    return labels


def format_number(value, as_percent=False):
    if as_percent:
        return f"{value:.0%}"
    if value >= 1000000:
        return f"{value/1000000:.1f}M"
    if value >= 1000:
        return f"{int(value/1000)}k"
    return str(int(value))


def build_discrete_legend(ax, bins, colors, title, as_percent=False, anchor=(0.0, 0.0), loc="lower left", extra_handles=None):
    labels = format_interval_labels(bins, as_percent=as_percent)
    handles = [Patch(facecolor=color, edgecolor="none", label=label) for color, label in zip(colors, labels)]
    if extra_handles:
        handles.extend(extra_handles)
    legend = ax.legend(
        handles=handles,
        title=title,
        loc=loc,
        bbox_to_anchor=anchor,
        frameon=True,
        facecolor="white",
        edgecolor="#cccccc",
        fontsize=7.6,
        title_fontsize=8.2,
        handleheight=1.2,
        handlelength=1.8,
        borderpad=0.6,
        labelspacing=0.45,
    )
    legend._legend_box.align = "left"
    return legend


def draw_choropleth(ax, df, value_column, bins, colors, title, subtitle, nuclei_df, province_outline_path):
    for _, row in df.iterrows():
        color, _ = classify_value(float(row[value_column]), bins, colors)
        line_width = 0.48 if row.get("area_kind") == "municipality" else 0.34
        patch = PathPatch(
            row["path"],
            facecolor=color,
            edgecolor="#111111",
            linewidth=line_width,
        )
        ax.add_patch(patch)

    if nuclei_df is not None and not nuclei_df.empty:
        sizes = nuclei_df["population"].apply(lambda pop: 12 + (pop / nuclei_df["population"].max()) * 90)
        ax.scatter(
            nuclei_df["x"],
            nuclei_df["y"],
            s=sizes,
            color="#8f8f8f",
            alpha=0.55,
            edgecolors="none",
            zorder=3,
        )

    if province_outline_path is not None:
        ax.add_patch(
            PathPatch(
                province_outline_path,
                facecolor="none",
                edgecolor="#111111",
                linewidth=1.15,
                zorder=4,
            )
        )

    ax.set_facecolor("#f7f4ec")
    if title:
        ax.text(0.0, 1.045, title, transform=ax.transAxes, fontsize=11.5, fontweight="bold", ha="left", va="bottom")
    if subtitle:
        ax.text(0.0, 1.005, subtitle, transform=ax.transAxes, fontsize=8.3, color="#4a4a4a", ha="left", va="bottom")
    ax.axis("off")


def draw_aggregated_internal_boundaries(ax, aggregated_df):
    for _, row in aggregated_df.iterrows():
        ax.add_patch(
            PathPatch(
                row["path"],
                facecolor="none",
                edgecolor="#111111",
                linewidth=0.12,
                hatch="...",
                alpha=0.14,
                zorder=4.5,
            )
        )


def add_labels(ax, df):
    for label, spec in LABEL_SPECS.items():
        subset = df[df["label"] == label]
        if subset.empty:
            continue
        item = subset.iloc[0]
        if spec.get("inline"):
            inline_text = spec.get("text", label)
            if label == "Madrid" and "share_workers_in_madrid_city_among_employed" in item:
                inline_text = f"Madrid\n{float(item['share_workers_in_madrid_city_among_employed']):.0%}"
            ax.text(
                float(item["label_x"]),
                float(item["label_y"]),
                inline_text,
                fontsize=spec.get("fontsize", 7.4),
                fontweight=spec.get("fontweight", "normal"),
                color="#202020",
                ha=spec.get("ha", "center"),
                va="center",
                bbox={"boxstyle": "round,pad=0.16", "facecolor": "white", "edgecolor": "none", "alpha": 0.88},
                zorder=5,
            )
            continue
        label_text = spec.get("text", label)
        if label == "Resto de Madrid":
            grouped_count = int(item.get("grouped_municipality_count", 0))
            grouped_population_pct = float(item.get("grouped_population_pct", 0.0))
            label_text = (
                "Grouped municipalities under\n"
                "40,000 inhabitants\n"
                f"{grouped_count} municipalities | {grouped_population_pct:.1f}% of province"
            )
        ax.annotate(
            label_text,
            xy=(float(item["label_x"]), float(item["label_y"])),
            xytext=spec["xytext"],
            textcoords="data",
            fontsize=spec.get("fontsize", 7.4),
            fontweight=spec.get("fontweight", "normal"),
            color="#202020",
            ha=spec.get("ha", "center"),
            va="center",
            bbox={"boxstyle": "round,pad=0.16", "facecolor": "white", "edgecolor": "none", "alpha": 0.88},
            arrowprops={"arrowstyle": "-", "color": "#5d5d5d", "lw": 0.7, "shrinkA": 2, "shrinkB": 2},
            zorder=5,
        )


def add_population_labels(ax, df, province_total):
    for label, spec in POPULATION_LABEL_SPECS.items():
        subset = df[df["label"] == label]
        if subset.empty:
            continue
        item = subset.iloc[0]
        if spec.get("inline"):
            inline_text = spec.get("text", label)
            if label == "Madrid" and "reference_population" in item:
                inline_text = f"Madrid\n{float(item['reference_population'])/1000000:.2f}M"
            ax.text(
                float(item["label_x"]),
                float(item["label_y"]),
                inline_text,
                fontsize=8.2 if label == "Madrid" else 7.4,
                fontweight="bold" if label == "Madrid" else "normal",
                color="#202020",
                ha=spec.get("ha", "center"),
                va="center",
                bbox={"boxstyle": "round,pad=0.18", "facecolor": "white", "edgecolor": "none", "alpha": 0.88},
                zorder=5,
            )
            continue
        label_text = spec.get("text", label)
        if label == "Resto de Madrid":
            grouped_count = int(item.get("grouped_municipality_count", 0))
            grouped_population_pct = float(item.get("grouped_population_pct", 0.0))
            grouped_population = float(item.get("reference_population", 0.0)) / 1000000
            label_text = (
                "Grouped municipalities under\n"
                "40,000 inhabitants\n"
                f"{grouped_count} municipalities | {grouped_population:.2f}M ({grouped_population_pct:.1f}%)"
            )
        ax.annotate(
            label_text,
            xy=(float(item["label_x"]), float(item["label_y"])),
            xytext=spec["xytext"],
            textcoords="data",
            fontsize=8.2 if label == "Madrid" else 7.4,
            fontweight="bold" if label == "Madrid" else "normal",
            color="#202020",
            ha=spec.get("ha", "center"),
            va="center",
            bbox={"boxstyle": "round,pad=0.18", "facecolor": "white", "edgecolor": "none", "alpha": 0.88},
            arrowprops={"arrowstyle": "-", "color": "#5d5d5d", "lw": 0.7, "shrinkA": 2, "shrinkB": 2},
            zorder=5,
        )

def add_scale_bar(ax, start_x, start_y, length_km=50, segment_km=25):
    km_per_degree_lon = 111.32 * math.cos(math.radians(40.45))
    total_deg = length_km / km_per_degree_lon
    segment_deg = segment_km / km_per_degree_lon

    ax.plot([start_x, start_x + total_deg], [start_y, start_y], color="#222222", lw=1.1, zorder=6)
    for idx in range(3):
        x = start_x + idx * segment_deg
        ax.plot([x, x], [start_y - 0.01, start_y + 0.01], color="#222222", lw=1.0, zorder=6)

    ax.text(start_x, start_y - 0.025, "0", fontsize=6.8, ha="center", va="top", color="#222222")
    ax.text(start_x + segment_deg, start_y - 0.025, f"{segment_km}", fontsize=6.8, ha="center", va="top", color="#222222")
    ax.text(start_x + total_deg, start_y - 0.025, f"{length_km} km", fontsize=6.8, ha="center", va="top", color="#222222")


def add_north_arrow(ax, x=0.97, y=0.07):
    ax.annotate(
        "N",
        xy=(x, y + 0.07),
        xytext=(x, y),
        xycoords="axes fraction",
        textcoords="axes fraction",
        ha="center",
        va="center",
        fontsize=8.2,
        fontweight="bold",
        arrowprops={"arrowstyle": "-|>", "lw": 1.0, "color": "#222222"},
        color="#222222",
        zorder=7,
    )


def draw_spain_context(fig, context_df, country_df):
    ax = fig.add_axes([0.44, 0.71, 0.19, 0.17])
    ax.set_facecolor("#e7f0f5")

    country_outlines = []
    for _, row in country_df.iterrows():
        iso3 = row.get("iso3")
        if iso3 == "ESP":
            facecolor = "none"
            edgecolor = "#666666"
            linewidth = 0.95
        else:
            facecolor = "#f7f7f7"
            edgecolor = "#8e8e8e"
            linewidth = 0.5
        patch = PathPatch(
            row["path"],
            facecolor=facecolor,
            edgecolor=edgecolor,
            linewidth=linewidth,
        )
        ax.add_patch(patch)
        country_outlines.append((row["path"], edgecolor, linewidth))

    for _, row in context_df.iterrows():
        ccaa = row["label"]
        color_index = sum(ord(ch) for ch in ccaa) % len(CCAA_CONTEXT_COLORS)
        facecolor = "#2f3b52" if row.get("is_madrid") else CCAA_CONTEXT_COLORS[color_index]
        patch = PathPatch(
            row["path"],
            facecolor=facecolor,
            edgecolor="#f7f7f7",
            linewidth=0.32,
        )
        ax.add_patch(patch)

    for path, edgecolor, linewidth in country_outlines:
        ax.add_patch(
            PathPatch(
                path,
                facecolor="none",
                edgecolor=edgecolor,
                linewidth=linewidth,
                zorder=5,
            )
        )

    ax.set_xlim(CONTEXT_BBOX[0], CONTEXT_BBOX[2])
    ax.set_ylim(CONTEXT_BBOX[1], CONTEXT_BBOX[3])
    ax.set_aspect("equal")
    ax.axis("off")
    madrid = context_df[context_df.get("is_madrid", False)]
    if not madrid.empty:
        ext = madrid.iloc[0]["path"].get_extents()
        rect_x = ext.xmin
        rect_y = ext.ymin
        rect_w = ext.xmax - ext.xmin
        rect_h = ext.ymax - ext.ymin
        ax.add_patch(
            plt.Rectangle(
                (rect_x, rect_y),
                rect_w,
                rect_h,
                fill=False,
                edgecolor="#111111",
                linewidth=0.8,
            )
        )

    ax.text(-4.9, 38.9, "Spain", fontsize=5.5, color="#5a5a5a")
    ax.text(-8.7, 39.4, "Portugal", fontsize=4.8, color="#5a5a5a", rotation=78)
    ax.text(0.6, 46.0, "France", fontsize=4.9, color="#5a5a5a")
    ax.text(6.0, 43.8, "Italy", fontsize=4.8, color="#5a5a5a")
    ax.text(-6.3, 34.4, "Morocco", fontsize=4.8, color="#5a5a5a")
    ax.text(-3.6, 33.8, "Algeria", fontsize=4.8, color="#5a5a5a")
    ax.text(-10.8, 39.0, "ATLANTIC OCEAN", fontsize=4.8, color="#6a7d8f", rotation=84)
    ax.text(1.5, 38.3, "MEDITERRANEAN", fontsize=4.8, color="#6a7d8f", rotation=8)
    return ax


def write_summary(dependence_df, population_df, output_dir):
    population_lookup = population_df[["mcvl_code", "reference_population"]].copy()
    summary = dependence_df.merge(population_lookup, on="mcvl_code", how="left")
    summary = summary[[
        "mcvl_code",
        "label",
        "area_kind",
        "reference_population",
        "sample_residents_total",
        "sample_employed_residents",
        "sample_workers_in_madrid_city",
        "share_workers_in_madrid_city_among_employed",
        "share_workers_in_madrid_city_among_all_residents",
    ]]
    summary.sort_values(
        ["sample_workers_in_madrid_city", "share_workers_in_madrid_city_among_employed"],
        ascending=[False, False],
        inplace=True,
    )
    csv_path = output_dir / f"{OUTPUT_STEM}_summary.csv"
    summary.to_csv(csv_path, index=False)
    return summary, csv_path


def dataframe_to_markdown(df):
    headers = list(df.columns)
    lines = [
        "| " + " | ".join(headers) + " |",
        "| " + " | ".join(["---"] * len(headers)) + " |",
    ]
    for _, row in df.iterrows():
        values = []
        for header in headers:
            value = row[header]
            if isinstance(value, float):
                values.append(f"{value:.6f}")
            else:
                values.append(str(value))
        lines.append("| " + " | ".join(values) + " |")
    return "\n".join(lines)


def write_report(summary, png_path, output_dir):
    top_dependence = summary.sort_values("share_workers_in_madrid_city_among_employed", ascending=False).head(8)
    top_volume = summary.head(8)

    report_lines = [
        "# Madrid Metropolitan Employment Dependence (2021)",
        "",
        "This example maps metropolitan employment dependence on Madrid city using MCVL-compatible disclosure-aware spatial units. The main indicator is the share of sampled employed residents in each unit who had at least one employment spell in the municipality of Madrid during 2021.",
        "",
        "## Interpretation",
        "",
        "The figure does not estimate a full origin-destination commuting matrix. Instead, it reconstructs a territorial gradient of labour-market integration with the metropolitan core while respecting the spatial aggregation rules of the MCVL.",
        "",
        "## Output map",
        "",
        f"![Madrid metropolitan employment dependence]({png_path.name})",
        "",
        "## Top spatial units by employment volume in Madrid city",
        "",
        dataframe_to_markdown(top_volume),
        "",
        "## Top spatial units by dependence share",
        "",
        dataframe_to_markdown(top_dependence),
        "",
        "## Notes",
        "",
        "- `28079` corresponds to the municipality of Madrid.",
        "- `28000` is the disclosure-aware MCVL unit that aggregates municipalities with population at or below 40,000 in the province of Madrid.",
        "- The mapped denominator is `sample_employed_residents`, not all sampled residents.",
        "- The companion panel provides a population reference using INE 2022 population aggregated to the same MCVL-compatible spatial units.",
    ]

    report_path = output_dir / f"{OUTPUT_STEM}_report.md"
    report_path.write_text("\n".join(report_lines) + "\n", encoding="utf-8")
    return report_path


def render_figure(dependence_df, population_df, context_df, country_df, nuclei_df, aggregated_df, province_outline_df, output_dir):
    output_dir.mkdir(parents=True, exist_ok=True)

    grouped_count = len(aggregated_df)
    grouped_population = float(population_df.loc[population_df["area_kind"] == "province_rest", "reference_population"].sum())
    grouped_population_pct = (grouped_population / float(population_df["reference_population"].sum()) * 100) if population_df["reference_population"].sum() else 0.0
    dependence_df = dependence_df.copy()
    population_df = population_df.copy()
    dependence_df["grouped_municipality_count"] = grouped_count
    dependence_df["grouped_population_pct"] = grouped_population_pct
    population_df["grouped_municipality_count"] = grouped_count
    population_df["grouped_population_pct"] = grouped_population_pct

    fig = plt.figure(figsize=(13.2, 7.3), dpi=220)
    gs = fig.add_gridspec(1, 2, width_ratios=[1.0, 1.08], left=0.05, right=0.96, top=0.91, bottom=0.22, wspace=0.08)
    ax_pop = fig.add_subplot(gs[0, 0])
    ax_dep = fig.add_subplot(gs[0, 1])

    fig.patch.set_facecolor("white")

    province_outline_path = province_outline_df.iloc[0]["path"] if not province_outline_df.empty else None

    draw_choropleth(
        ax_pop,
        population_df,
        "reference_population",
        POPULATION_BINS,
        POPULATION_COLORS,
        None,
        None,
        nuclei_df,
        province_outline_path,
    )
    draw_aggregated_internal_boundaries(ax_pop, aggregated_df)

    draw_choropleth(
        ax_dep,
        dependence_df,
        "share_workers_in_madrid_city_among_employed",
        DEPENDENCE_BINS,
        DEPENDENCE_COLORS,
        None,
        None,
        nuclei_df,
        province_outline_path,
    )
    draw_aggregated_internal_boundaries(ax_dep, aggregated_df)

    ax_pop.text(0.00, 1.01, "A", transform=ax_pop.transAxes, fontsize=14, fontweight="bold", ha="left", va="top")
    ax_dep.text(0.00, 1.01, "B", transform=ax_dep.transAxes, fontsize=14, fontweight="bold", ha="left", va="top")
    ax_pop.text(
        0.11,
        0.992,
        f"Province total: {population_df['reference_population'].sum()/1000000:.2f}M",
        transform=ax_pop.transAxes,
        fontsize=8.6,
        fontweight="bold",
        ha="left",
        va="top",
    )

    add_population_labels(ax_pop, population_df, population_df["reference_population"].sum())
    add_labels(ax_dep, dependence_df)

    combined_bounds = [math.inf, math.inf, -math.inf, -math.inf]
    for frame in (population_df, dependence_df):
        for _, row in frame.iterrows():
            ext = row["path"].get_extents()
            combined_bounds[0] = min(combined_bounds[0], ext.xmin)
            combined_bounds[1] = min(combined_bounds[1], ext.ymin)
            combined_bounds[2] = max(combined_bounds[2], ext.xmax)
            combined_bounds[3] = max(combined_bounds[3], ext.ymax)

    minx, miny, maxx, maxy = combined_bounds
    padx = (maxx - minx) * 0.06
    pady = (maxy - miny) * 0.06
    for ax in (ax_pop, ax_dep):
        ax.set_xlim(minx - padx, maxx + padx)
        ax.set_ylim(miny - pady, maxy + pady)
        ax.set_aspect("equal")

    scale_y = miny - pady * 0.68
    scale_center_x = (minx + maxx) / 2
    km_per_degree_lon = 111.32 * math.cos(math.radians(40.45))
    total_deg = 50 / km_per_degree_lon
    add_scale_bar(ax_pop, scale_center_x - total_deg / 2, scale_y)
    add_north_arrow(ax_dep, x=0.945, y=0.80)

    grouped_handle = Patch(
        facecolor="white",
        edgecolor="#111111",
        hatch="...",
        linewidth=0.18,
        label="Grouped municipalities",
    )

    build_discrete_legend(
        ax_pop,
        POPULATION_BINS,
        POPULATION_COLORS,
        "Reference population",
        as_percent=False,
        anchor=(0.0, -0.09),
        extra_handles=[grouped_handle],
    )
    build_discrete_legend(
        ax_dep,
        DEPENDENCE_BINS,
        DEPENDENCE_COLORS,
        "Employment dependence",
        as_percent=True,
        anchor=(0.79, -0.09),
        extra_handles=[grouped_handle],
    )

    ax_dep.text(
        0.43,
        -0.055,
        "Work dependence:\nshare of employed residents with at least one\nemployment spell in Madrid city (28079).",
        transform=ax_dep.transAxes,
        fontsize=7.2,
        color="#444444",
        ha="left",
        va="bottom",
    )

    draw_spain_context(fig, context_df, country_df)

    fig.text(
        0.05,
        0.03,
        "Sources: MCVL 2021; CNIG BDLJE municipal boundaries; INE municipal population 2022; grey circles mark major municipal population nuclei; MCVL code 28000 groups municipalities under 40,000 inhabitants.",
        fontsize=7.8,
        color="#555555",
        ha="left",
    )

    png_path = output_dir / f"{OUTPUT_STEM}.png"
    pdf_path = output_dir / f"{OUTPUT_STEM}.pdf"
    fig.savefig(png_path, bbox_inches="tight")
    fig.savefig(pdf_path, bbox_inches="tight")
    plt.close(fig)
    return png_path, pdf_path


def main():
    args = parse_args()
    output_dir = Path(args.output_dir).expanduser().resolve()

    conn = connect(args)
    try:
        if args.build_view:
            rebuild_views(conn)

        dependence_rows = fetch_rows(conn, DEPENDENCE_QUERY)
        population_rows = fetch_rows(conn, POPULATION_QUERY)
        context_rows = fetch_rows(conn, build_ccaa_context_query())
        country_rows = fetch_country_context_rows()
        province_outline_rows = fetch_rows(conn, PROVINCE_OUTLINE_QUERY)
        nuclei_rows = fetch_rows(conn, NUCLEI_QUERY)
        aggregated_rows = fetch_rows(conn, AGGREGATED_MUNICIPALITIES_QUERY)
    finally:
        conn.close()

    if not dependence_rows or not population_rows:
        raise SystemExit("Required example rows were not returned from the database views")

    dependence_df, _ = rows_to_dataframe(dependence_rows)
    population_df, _ = rows_to_dataframe(population_rows)
    context_df, _ = rows_to_dataframe(context_rows)
    country_df, _ = rows_to_dataframe(country_rows)
    province_outline_df, _ = rows_to_dataframe(province_outline_rows)
    aggregated_df, _ = rows_to_dataframe(aggregated_rows)
    nuclei_df = pd.DataFrame.from_records(nuclei_rows)

    png_path, pdf_path = render_figure(dependence_df, population_df, context_df, country_df, nuclei_df, aggregated_df, province_outline_df, output_dir)
    summary, csv_path = write_summary(dependence_df, population_df, output_dir)
    report_path = write_report(summary, png_path, output_dir)

    print(f"Wrote map PNG: {png_path}")
    print(f"Wrote map PDF: {pdf_path}")
    print(f"Wrote summary CSV: {csv_path}")
    print(f"Wrote markdown report: {report_path}")


if __name__ == "__main__":
    main()
