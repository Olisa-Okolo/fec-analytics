import os
import pandas as pd
import requests
import streamlit as st

SEMANTIC_VIEW = "FEC_ANALYTICS.ANALYTICS.FEC_CONTRIBUTIONS_SV"
API_ENDPOINT = "/api/v2/cortex/analyst/message"
API_TIMEOUT_S = 50

session = st.connection("snowflake").session()

st.title("Ask the FEC data")
st.caption(
    "Plain-English questions about 2023-2024 individual contributions from Maryland donors, "
    "answered by Snowflake Cortex Analyst over a governed semantic view."
)

if "messages" not in st.session_state:
    st.session_state.messages = []


def get_token():
    with open("/snowflake/session/token") as f:
        return f.read().strip()


def ask_analyst(messages):
    resp = requests.post(
        f"https://{os.environ['SNOWFLAKE_HOST']}{API_ENDPOINT}",
        headers={
            "Authorization": f"Bearer {get_token()}",
            "X-Snowflake-Authorization-Token-Type": "OAUTH",
            "Accept": "application/json",
        },
        json={"messages": messages, "semantic_view": SEMANTIC_VIEW},
        timeout=API_TIMEOUT_S,
    )
    if not resp.ok:
        raise RuntimeError(f"Cortex Analyst error {resp.status_code}: {resp.text}")
    return resp.json()

def show_content(items, run_sql=True):
    for item in items:
        if item["type"] == "text":
            st.markdown(item["text"])
        elif item["type"] == "suggestions":
            st.markdown("**Try asking:**")
            for suggestion in item["suggestions"]:
                st.markdown(f"- {suggestion}")
        elif item["type"] == "sql":
            with st.expander("SQL written by Cortex Analyst"):
                st.code(item["statement"], language="sql")
            if run_sql:
                df = session.sql(item["statement"]).to_pandas()
                st.dataframe(df, use_container_width=True)
                if len(df.columns) == 2 and len(df) > 1:
                    numeric = [
                        c for c in df.columns
                        if not pd.api.types.is_datetime64_any_dtype(df[c])
                        and pd.to_numeric(df[c], errors="coerce").notna().any()
                    ]
                    if len(numeric) == 1:
                        value = numeric[0]
                        label = next(c for c in df.columns if c != value)
                        df[value] = pd.to_numeric(df[value])
                        st.bar_chart(df, x=label, y=value)


# Show earlier turns (text and SQL only, so old queries are not re-run)
for message in st.session_state.messages:
    with st.chat_message("user" if message["role"] == "user" else "assistant"):
        show_content(message["content"], run_sql=False)

prompt = st.chat_input("e.g. Which candidates raised the most from small donors?")
if prompt:
    st.session_state.messages.append({"role": "user", "content": [{"type": "text", "text": prompt}]})
    with st.chat_message("user"):
        st.markdown(prompt)
    with st.chat_message("assistant"):
        with st.spinner("Thinking..."):
            try:
                response = ask_analyst(st.session_state.messages)
                content = response["message"]["content"]
                show_content(content)
                st.session_state.messages.append({"role": "analyst", "content": content})
            except Exception as err:
                st.error(str(err))
                st.session_state.messages.pop()