import streamlit as st
import pandas as pd
import plotly.express as px

st.set_page_config(page_title="Zippto Night Owl", page_icon="🦉", layout="wide")
st.title("🦉 Zippto Night Owl")
st.caption("Late-night grocery delivery profitability · India AI Open Round 2")

cities = pd.DataFrame([
    {"City":"Bengaluru","Night orders":10070,"CM / night order":-1.77,"Orders / store-night":44.96},
    {"City":"Mumbai","Night orders":8973,"CM / night order":-9.41,"Orders / store-night":40.06},
    {"City":"Gurugram","Night orders":5239,"CM / night order":-50.65,"Orders / store-night":23.39},
    {"City":"Hyderabad","Night orders":5061,"CM / night order":-52.14,"Orders / store-night":22.59},
])
periods = pd.DataFrame([
    {"Period":"Night (00:00–03:59 IST)","Delivered orders":29343,"AOV (₹)":475.08,"On-time %":80.31,"Refund rate %":2.72,"CM / order (₹)":-21.52},
    {"Period":"Day","Delivered orders":144383,"AOV (₹)":575.30,"On-time %":66.58,"Refund rate %":1.81,"CM / order (₹)":97.17},
])
a,b,c,d = st.columns(4)
a.metric("Delivered orders","316,981")
b.metric("Night order share","16.89%")
c.metric("Night CM / order","−₹21.52")
d.metric("Night repeat rate","85.72%")
st.divider()
st.subheader("Night vs day")
st.dataframe(periods, hide_index=True, use_container_width=True)
st.subheader("City-level night profitability")
st.dataframe(cities, hide_index=True, use_container_width=True)
fig = px.bar(cities.sort_values("CM / night order"), x="City", y="CM / night order",
             color="CM / night order", color_continuous_scale="RdYlGn",
             title="Contribution margin per night order by city (₹)")
st.plotly_chart(fig, use_container_width=True)
st.subheader("Free-delivery experiment")
x,y,z = st.columns(3)
x.metric("Night orders / assigned user · Free delivery","0.7467")
y.metric("Control","0.6501")
z.metric("Frequency lift","+14.85%")
st.write("Conversion: 21.53% treatment vs 21.18% control; difference was not statistically significant (p = 0.377).")
st.info("Recommendation: end blanket free night delivery. Test a ₹499–₹599 minimum-order-value waiver; retain and reprice dense Bengaluru/Mumbai operations, and consolidate lower-density Gurugram/Hyderabad hubs.")
st.caption("Definitions: Night is 00:00 inclusive to 04:00 exclusive IST. Since launch is 28 Sep 2026 onward. Metrics are based on cleaned delivered orders; experiment denominator includes all 42,000 assigned users.")
st.caption("Privacy: this public dashboard displays aggregated results only; raw order/customer-level data is not published.")
