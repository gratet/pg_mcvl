#!/usr/bin/env python3
import argparse
import math
import os
import textwrap
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
import psycopg2


ROOT_DIR = Path(__file__).resolve().parents[2]
EXAMPLE_DIR = Path(__file__).resolve().parent
SQL_DIR = EXAMPLE_DIR / "sql"
SQL_FILES = [
    SQL_DIR / "seville_labour_profile_2021.sql",
    SQL_DIR / "seville_labour_profile_2021_diagnostics.sql",
]
DEFAULT_OUTPUT_DIR = ROOT_DIR / "sandbox" / "example_outputs" / "seville_labour_profile_2021"
OUTPUT_STEM = "seville_labour_profile_2021"

PROFILE_QUERY = "SELECT * FROM seville_labour_profile_2021 ORDER BY workforce_count DESC, sector_group, education_group;"
DIAGNOSTICS_QUERY = "SELECT * FROM seville_labour_profile_2021_diagnostics;"
COHORT_QUERY = "SELECT COUNT(*) AS workers FROM seville_city_worker_cohort_2021;"


def parse_args():
    parser = argparse.ArgumentParser(
        description="Build the Seville labour-profile example outputs"
    )
    parser.add_argument(
        "--build-view",
        action="store_true",
        help="Rebuild the example materialized views before exporting outputs",
    )
    parser.add_argument(
        "--output-dir",
        default=str(DEFAULT_OUTPUT_DIR),
        help="Directory where the exported outputs are written",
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


def query_dataframe(conn, sql):
    return pd.read_sql_query(sql, conn)


def format_k_rounded(value):
    rounded = int(round(value / 100.0) * 100)
    if rounded >= 1000:
        return f"{rounded / 1000:.1f}k"
    return str(rounded)


def dataframe_to_markdown(df):
    if df.empty:
        return "No rows available."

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
                values.append(f"{value:.4f}")
            else:
                values.append(str(value))
        lines.append("| " + " | ".join(values) + " |")
    return "\n".join(lines)


def format_publication_table(df):
    pretty = df.copy()
    if pretty.empty:
        return pretty

    pretty["% temporary days"] = pretty["% temporary days"].map(lambda x: f"{x:.1f}")
    pretty["Median days with contract"] = pretty["Median days with contract"].map(lambda x: f"{x:.0f}")
    pretty["Mean sign-ups"] = pretty["Mean sign-ups"].map(lambda x: f"{x:.2f}")
    pretty["Median earnings proxy"] = pretty["Median earnings proxy"].map(lambda x: f"{x:,.0f}")
    return pretty


def write_latex_table(output_dir, publication_df):
    latex_path = output_dir / f"{OUTPUT_STEM}_paper_table.tex"
    if publication_df.empty:
        latex_path.write_text("% No rows available for paper table\n", encoding="utf-8")
        return latex_path

    latex = publication_df.to_latex(
        index=False,
        escape=False,
        column_format="llrrrrr",
        caption="Compact excerpt of the Seville labour-market profile example.",
        label="tab:seville-labour-profile-example",
    )
    latex_path.write_text(latex, encoding="utf-8")
    return latex_path


def build_faceted_plot(profile_df, diagnostics_df, cohort_df, output_dir):
    plot_df = profile_df[
        (profile_df["education_group"] != "Unknown or missing") &
        (profile_df["sector_group"] != "Unknown or missing") &
        (profile_df["workforce_count"] >= 100)
    ].copy()

    if plot_df.empty:
        return None, None

    sector_order = (
        plot_df.groupby("sector_group", as_index=False)["workforce_count"]
        .sum()
        .sort_values("workforce_count", ascending=False)["sector_group"]
        .tolist()
    )

    education_order = ["Primary or less", "Secondary", "Tertiary"]
    colors = {
        "Primary or less": "#c27b43",
        "Secondary": "#4aa0c8",
        "Tertiary": "#2b5a9a",
    }

    metrics = [
        ("workforce_count", "Workers (thousands)", lambda s: s / 1000.0),
        ("immigrant_background_share", "Immigrant background (%)", lambda s: s * 100.0),
        ("mean_temporary_days_share", "Temporary days (%)", lambda s: s * 100.0),
        ("median_earnings_proxy", "Median earnings proxy (EUR thousands)", lambda s: s / 1000.0),
    ]

    fig, axes = plt.subplots(2, 2, figsize=(10.6, 7.4), dpi=220, sharey=True)
    fig.patch.set_facecolor("white")
    axes = axes.flatten()

    y_positions = {sector: idx for idx, sector in enumerate(sector_order[::-1])}

    for ax_idx, (metric, title, transform) in enumerate(metrics):
        ax = axes[ax_idx]
        ax.set_facecolor("#fbfbfb")
        ax.grid(axis="x", color="#dddddd", linewidth=0.6)
        ax.set_axisbelow(True)

        metric_df = plot_df[plot_df["sector_group"].isin(y_positions)].copy()
        span_df = (
            metric_df.groupby("sector_group")[metric]
            .agg(["min", "max"])
            .reset_index()
        )
        span_df.columns = ["sector_group", "min_value", "max_value"]
        for _, row in span_df.iterrows():
            y = y_positions[row["sector_group"]]
            ax.hlines(
                y=y,
                xmin=transform(pd.Series([row["min_value"]])).iloc[0],
                xmax=transform(pd.Series([row["max_value"]])).iloc[0],
                color="#9a9a9a",
                linewidth=1.0,
                zorder=2,
            )

        for education in education_order:
            subset = plot_df[plot_df["education_group"] == education].copy()
            subset = subset[subset["sector_group"].isin(y_positions)]
            xs = transform(subset[metric])
            ys = subset["sector_group"].map(y_positions)
            ax.scatter(xs, ys, s=44, color=colors[education], edgecolors="white", linewidths=0.5, label=education, zorder=3)

        ax.set_title(title, fontsize=10.2, loc="left")
        ax.tick_params(axis="x", labelsize=8)
        if ax_idx % 2 == 0:
            ax.set_yticks(list(y_positions.values()))
            ax.set_yticklabels(list(y_positions.keys()), fontsize=8.4)
        else:
            ax.set_yticks(list(y_positions.values()))
            ax.tick_params(axis="y", left=False, labelleft=False)

    handles = [
        plt.Line2D([0], [0], marker="o", color="w", markerfacecolor=colors[label], markersize=8, label=label)
        for label in education_order
    ]
    fig.legend(
        handles=handles,
        title="Education group",
        loc="lower center",
        bbox_to_anchor=(0.5, 0.055),
        ncol=3,
        frameon=False,
        fontsize=9,
        title_fontsize=9.5,
    )

    cohort_size = int(cohort_df.iloc[0]["workers"]) if not cohort_df.empty else 0
    immigrant_share = float(diagnostics_df.iloc[0]["immigrant_background_share"]) if not diagnostics_df.empty else 0.0
    note_text = textwrap.fill(
        "Sample: MCVL 2021 workers with at least one Social Security affiliation spell in Seville municipality "
        f"(41091), n = {cohort_size:,}. Source: MCVL 2021; earnings proxy from linked tax records. "
        f"Immigrant background = foreign birth country and/or non-Spanish nationality ({immigrant_share:.1%} of cohort). "
        "Unknown-or-missing education groups and cells with N < 100 are omitted from the plot.",
        width=125,
    )
    fig.text(
        0.05,
        0.006,
        note_text,
        fontsize=8.0,
        color="#444444",
        ha="left",
        va="bottom",
    )
    fig.tight_layout(rect=[0.03, 0.14, 0.99, 0.98])

    png_path = output_dir / f"{OUTPUT_STEM}_facets.png"
    pdf_path = output_dir / f"{OUTPUT_STEM}_facets.pdf"
    fig.savefig(png_path)
    fig.savefig(pdf_path)
    plt.close(fig)
    return png_path, pdf_path


def build_excerpt(profile_df):
    if profile_df.empty:
        return profile_df.copy()

    excerpt = profile_df.copy()
    excerpt["N (rounded)"] = excerpt["workforce_count"].apply(format_k_rounded)
    excerpt["% temporary days"] = (excerpt["mean_temporary_days_share"] * 100).round(1)
    excerpt.rename(
        columns={
            "sector_group": "Sector group",
            "education_group": "Education group",
            "median_days_worked": "Median days with contract",
            "mean_signups_in_year": "Mean sign-ups",
            "median_earnings_proxy": "Median earnings proxy",
        },
        inplace=True,
    )
    excerpt = excerpt[
        [
            "Sector group",
            "Education group",
            "N (rounded)",
            "% temporary days",
            "Median days with contract",
            "Mean sign-ups",
            "Median earnings proxy",
        ]
    ]
    return excerpt.head(12)


def write_report(output_dir, cohort_df, diagnostics_df, excerpt_df):
    cohort_size = int(cohort_df.iloc[0]["workers"]) if not cohort_df.empty else 0
    diagnostics = diagnostics_df.iloc[0].to_dict() if not diagnostics_df.empty else {}

    report_lines = [
        "# Seville Labour Profile (2021)",
        "",
        "This example implements a single-edition, cross-sectional labour-market profile for the municipality of Seville (`41091`) using harmonised MCVL definitions.",
        "",
        "## Construction logic",
        "",
        "- Cohort: workers with at least one employment spell located in Seville during 2021.",
        "- Sector group: dominant sector by days with contract in Seville during the year.",
        "- Sector labels are derived from dominant 2-digit CNAE-2009 groups: Primary activities (01-03), Industry and construction (05-43), Market services (45-53 and 58-82), Hospitality and food services (55-56), Public and welfare services (84-88), and Other services.",
        "- Education group: harmonised from `mcvl.person.education_level`.",
        "- Immigrant background: foreign birth country and/or non-Spanish nationality.",
        "- Employment-quality indicators: temporality (share of temporary days) and discontinuity (mean sign-ups within the year).",
        "- Earnings proxy: annual labour-related tax retributions when observed in the tax tables.",
        "",
        "## Diagnostics",
        "",
        f"- Cohort size: `{cohort_size}` workers",
        f"- Immigrant-background share: `{diagnostics.get('immigrant_background_share', 0):.4f}`",
        f"- Missing education share: `{diagnostics.get('missing_education_share', 0):.4f}`",
        f"- Missing sector share: `{diagnostics.get('missing_sector_share', 0):.4f}`",
        f"- Missing earnings-proxy share: `{diagnostics.get('missing_earnings_proxy_share', 0):.4f}`",
        "",
        "## Compact excerpt",
        "",
        dataframe_to_markdown(excerpt_df),
        "",
        "## Notes",
        "",
        "- The compact excerpt is intended for the main paper or a short appendix table.",
        "- Full aggregated outputs and diagnostics are exported alongside this report as supplementary repository artefacts.",
    ]

    report_path = output_dir / f"{OUTPUT_STEM}_report.md"
    report_path.write_text("\n".join(report_lines) + "\n", encoding="utf-8")
    return report_path


def main():
    args = parse_args()
    output_dir = Path(args.output_dir).expanduser().resolve()
    output_dir.mkdir(parents=True, exist_ok=True)

    conn = connect(args)
    try:
        if args.build_view:
            rebuild_views(conn)
        profile_df = query_dataframe(conn, PROFILE_QUERY)
        diagnostics_df = query_dataframe(conn, DIAGNOSTICS_QUERY)
        cohort_df = query_dataframe(conn, COHORT_QUERY)
    finally:
        conn.close()

    excerpt_df = build_excerpt(profile_df)
    publication_df = format_publication_table(excerpt_df)

    full_csv = output_dir / f"{OUTPUT_STEM}_full.csv"
    excerpt_csv = output_dir / f"{OUTPUT_STEM}_excerpt.csv"
    diagnostics_csv = output_dir / f"{OUTPUT_STEM}_diagnostics.csv"

    profile_df.to_csv(full_csv, index=False)
    excerpt_df.to_csv(excerpt_csv, index=False)
    diagnostics_df.to_csv(diagnostics_csv, index=False)
    latex_path = write_latex_table(output_dir, publication_df)
    facets_png, facets_pdf = build_faceted_plot(profile_df, diagnostics_df, cohort_df, output_dir)
    report_path = write_report(output_dir, cohort_df, diagnostics_df, excerpt_df)

    print(f"Wrote full profile CSV: {full_csv}")
    print(f"Wrote excerpt CSV: {excerpt_csv}")
    print(f"Wrote diagnostics CSV: {diagnostics_csv}")
    print(f"Wrote LaTeX table: {latex_path}")
    if facets_png and facets_pdf:
        print(f"Wrote facets PNG: {facets_png}")
        print(f"Wrote facets PDF: {facets_pdf}")
    print(f"Wrote markdown report: {report_path}")


if __name__ == "__main__":
    main()
