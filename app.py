import streamlit as st
import pandas as pd
import plotly.express as px

st.set_page_config(
    page_title="Zippto Night Owl | Night Economics",
    page_icon="🦉",
    layout="wide",
    initial_sidebar_state="expanded",
)

# All figures below are aggregated findings from the validated project reports.
# No customer-level or order-level records are loaded or published.
CITIES = pd.DataFrame([
    {"City": "Bengaluru", "Night orders": 10070, "CM / order (₹)": -1.77,
     "Orders / store-night": 44.96, "Static ₹25 fee scenario (₹)": 11.49,
     "Suggested action": "Retain; pilot repricing"},
    {"City": "Mumbai", "Night orders": 8973, "CM / order (₹)": -9.41,
     "Orders / store-night": 40.06, "Static ₹25 fee scenario (₹)": 4.26,
     "Suggested action": "Retain; pilot repricing"},
    {"City": "Gurugram", "Night orders": 5239, "CM / order (₹)": -50.65,
     "Orders / store-night": 23.39, "Static ₹25 fee scenario (₹)": None,
     "Suggested action": "Review hub consolidation"},
    {"City": "Hyderabad", "Night orders": 5061, "CM / order (₹)": -52.14,
     "Orders / store-night": 22.59, "Static ₹25 fee scenario (₹)": None,
     "Suggested action": "Review hub consolidation"},
])

PERIODS = pd.DataFrame([
    {"Period": "Night (00:00–03:59 IST)", "Delivered orders since launch": 29343,
     "AOV (₹)": 475.08, "On-time delivery (%)": 80.31,
     "Refund rate (%)": 2.72, "CM / order (₹)": -21.52},
    {"Period": "Day", "Delivered orders since launch": 144383,
     "AOV (₹)": 575.30, "On-time delivery (%)": 66.58,
     "Refund rate (%)": 1.81, "CM / order (₹)": 97.17},
])

st.title("🦉 Zippto Night Owl")
st.caption("Late-night grocery delivery profitability · India AI Open · Round 2")
st.markdown(
    "### Are late-night grocery orders making or losing money?\n"
    "A decision dashboard for understanding night demand, unit economics, "
    "city differences, and the free-delivery experiment."
)

with st.sidebar:
    st.header("Explore the analysis")
    st.write("Use the tabs to move from the overall business result to city actions and experiment evidence.")
    st.divider()
    st.caption("Analysis window")
    st.write("3 Aug – 22 Nov 2026")
    st.caption("Night definition")
    st.write("00:00 inclusive to 04:00 exclusive · IST")
    st.caption("Since-launch period")
    st.write("28 Sep 2026 onward")
    st.divider()
    st.caption("Data privacy")
    st.write("This dashboard contains aggregated metrics only. No customer-level or order-level records are exposed.")

m1, m2, m3, m4 = st.columns(4)
m1.metric("Cleaned delivered orders", "316,981", help="Full 16-week analysis window.")
m2.metric("Night share since launch", "16.89%", help="29,343 of 173,726 delivered orders since 28 Sep 2026.")
m3.metric("Night contribution / order", "−₹21.52", help="Compared with +₹97.17 for day orders since launch.")
m4.metric("Night repeat rate", "85.72%", help="7,687 of 8,968 night customers placed at least two night orders.")

overview, cities_tab, experiment_tab, methods_tab = st.tabs([
    "Business overview", "City economics", "Free-delivery experiment", "Methodology & downloads"
])

with overview:
    st.subheader("Night vs day: demand is real, economics are not")
    st.caption("The comparison below is for the since-launch period only; it is not the full 16-week total.")
    st.dataframe(PERIODS, hide_index=True, use_container_width=True)

    left, right = st.columns(2)
    with left:
        fig = px.bar(
            PERIODS, x="Period", y="CM / order (₹)", color="Period",
            title="Contribution margin per delivered order",
            labels={"Period": "", "CM / order (₹)": "₹ per order"},
            color_discrete_sequence=["#e07a5f", "#4c9f70"],
        )
        fig.add_hline(y=0, line_dash="dash", line_color="gray")
        fig.update_layout(showlegend=False)
        st.plotly_chart(fig, use_container_width=True)
    with right:
        service = PERIODS.melt(
            id_vars="Period",
            value_vars=["On-time delivery (%)", "Refund rate (%)"],
            var_name="Measure", value_name="Rate (%)"
        )
        fig = px.bar(
            service, x="Period", y="Rate (%)", color="Measure", barmode="group",
            title="Service and refund rates",
            labels={"Period": "", "Rate (%)": "Percent"},
        )
        st.plotly_chart(fig, use_container_width=True)

    st.info(
        "**Business read:** Night orders are more repeat-heavy, but have a lower AOV, "
        "higher refund rate, and negative contribution margin. The goal should be to "
        "retain profitable demand—not subsidize every night order."
    )
    st.markdown("**Decision direction**")
    st.write(
        "End blanket free night delivery. Pilot a ₹499–₹599 minimum-order-value waiver, "
        "measure contribution margin and conversion together, and manage night operations by city."
    )

with cities_tab:
    st.subheader("The city average hides two very different operating models")
    st.caption("City metrics are for night orders since launch. The ₹25 fee column is a static, volume-held-constant scenario—not a causal forecast.")
    selected_cities = st.multiselect(
        "Filter cities", CITIES["City"].tolist(), default=CITIES["City"].tolist()
    )
    if not selected_cities:
        st.warning("Select at least one city to display its night economics.")
        st.stop()
    city_view = CITIES.loc[CITIES["City"].isin(selected_cities)].copy()
    selected_city = st.selectbox("Inspect a city", selected_cities)
    city_row = city_view.loc[city_view["City"] == selected_city].iloc[0]

    c1, c2, c3 = st.columns(3)
    c1.metric("Night orders", f"{int(city_row['Night orders']):,}")
    c2.metric("CM per night order", f"₹{city_row['CM / order (₹)']:.2f}")
    c3.metric("Orders / store-night", f"{city_row['Orders / store-night']:.2f}")

    st.markdown(f"**Suggested action: {city_row['Suggested action']}**")
    scenario_value = city_row["Static ₹25 fee scenario (₹)"]
    if pd.notna(scenario_value):
        st.write(
            f"The CFO memo reports a static fee-restoration scenario of ₹{scenario_value:.2f} "
            "contribution margin per night order, assuming order volume does not change."
        )
    else:
        st.write("A city-specific fee-restoration scenario was not reported in the CFO memo.")

    fig = px.bar(
        city_view.sort_values("CM / order (₹)"),
        x="City", y="CM / order (₹)", color="CM / order (₹)",
        color_continuous_scale="RdYlGn", color_continuous_midpoint=0,
        title="Night contribution margin by selected city (₹ per order)",
        hover_data=["Night orders", "Orders / store-night", "Suggested action"],
    )
    fig.add_hline(y=0, line_dash="dash", line_color="gray")
    st.plotly_chart(fig, use_container_width=True)
    st.dataframe(
        city_view[["City", "Night orders", "CM / order (₹)", "Orders / store-night",
                   "Static ₹25 fee scenario (₹)", "Suggested action"]],
        hide_index=True, use_container_width=True
    )
    st.warning(
        "Bengaluru and Mumbai are close to break-even; Gurugram and Hyderabad have "
        "substantially weaker night unit economics. Any pricing or hub change should be "
        "piloted and evaluated against contribution margin, conversion, and demand."
    )

with experiment_tab:
    st.subheader("Free delivery increased order frequency—not proven conversion")
    e1, e2, e3 = st.columns(3)
    e1.metric("Free-delivery group", "0.7467", help="Night orders per assigned user.")
    e2.metric("Control group", "0.6501", help="Night orders per assigned user.")
    e3.metric("Frequency lift", "+14.85%")

    exp = pd.DataFrame([
        {"Group": "Free delivery", "Night orders / assigned user": 0.7467, "Conversion (%)": 21.53},
        {"Group": "Control", "Night orders / assigned user": 0.6501, "Conversion (%)": 21.18},
    ])
    left, right = st.columns(2)
    with left:
        fig = px.bar(
            exp, x="Group", y="Night orders / assigned user", color="Group",
            title="Night order frequency per assigned user",
            text_auto=".4f",
        )
        fig.update_layout(showlegend=False)
        st.plotly_chart(fig, use_container_width=True)
    with right:
        fig = px.bar(
            exp, x="Group", y="Conversion (%)", color="Group",
            title="Conversion rate",
            text_auto=".2f",
        )
        fig.update_layout(showlegend=False)
        st.plotly_chart(fig, use_container_width=True)

    st.warning(
        "Conversion was 21.53% for treatment vs 21.18% for control; "
        "the difference was not statistically significant (p = 0.377)."
    )
    st.write(
        "The experiment denominator is all **42,000 randomized users**, including users "
        "who placed zero orders (intention-to-treat). Frequency lift decayed from +36.57% "
        "in launch week 1 to −0.03% in week 8, so early novelty should not be treated "
        "as a stable long-term effect."
    )
    st.markdown("**Recommended next test**")
    st.write(
        "Pilot a ₹499–₹599 minimum-order-value waiver with a holdout group. Track "
        "contribution margin per assigned user, conversion, order frequency, AOV, "
        "refunds, and repeat behaviour—not order count alone."
    )

with methods_tab:
    st.subheader("Definitions, validation, and responsible use")
    st.markdown(
        """
        - **Analysis window:** 16 complete weeks, 3 Aug–22 Nov 2026 IST.
        - **Night:** 00:00 inclusive to 04:00 exclusive IST.
        - **Since launch:** 28 Sep 2026 onward.
        - **Order metrics:** cleaned, delivered, non-test orders.
        - **Experiment:** intention-to-treat across all 42,000 assigned users, including zero-order users.
        - **Privacy:** only aggregated outputs are published; raw data and customer/order-level records are excluded.
        """
    )
    st.markdown("**Validation record**")
    checks = pd.DataFrame([
        {"Check": "Data-cleaning assertions", "Passed": "12 / 12"},
        {"Check": "SQL vs Pandas metric checks", "Passed": "21 / 21"},
        {"Check": "Independent automated audit", "Passed": "8 / 8"},
    ])
    st.dataframe(checks, hide_index=True, use_container_width=True)
    st.markdown("**Known interpretation guardrails**")
    st.write(
        "The static ₹25 fee-restoration scenario holds volume constant. It is a sensitivity "
        "scenario, not a causal forecast. Refund-accounting sensitivity also matters: "
        "the CFO memo reports night CM of −₹24.36/order under a 22% lost-margin assumption "
        "and −₹34.44/order under a 100% loss assumption."
    )

    st.download_button(
        "Download aggregated city metrics (CSV)",
        data=CITIES.to_csv(index=False).encode("utf-8"),
        file_name="zippto_night_city_metrics.csv",
        mime="text/csv",
        use_container_width=True,
    )
    st.download_button(
        "Download night vs day metrics (CSV)",
        data=PERIODS.to_csv(index=False).encode("utf-8"),
        file_name="zippto_night_vs_day.csv",
        mime="text/csv",
        use_container_width=True,
    )

st.divider()
st.caption(
    "Zippto Night Owl · Public decision dashboard · Figures are reproduced from the "
    "project's aggregated reports. No raw customer or order records are included."
)
