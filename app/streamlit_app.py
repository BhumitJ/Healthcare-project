"""Streamlit demo: adverse-outcome risk from age and abnormal lab count.

Run from the repository root:
    streamlit run app/streamlit_app.py

Demo only. The model is trained on synthetic data.
"""
from pathlib import Path

import joblib
import pandas as pd
import streamlit as st

MODEL_PATH = Path(__file__).resolve().parent.parent / "models" / "risk_model.joblib"


@st.cache_resource
def load_model():
    return joblib.load(MODEL_PATH)


model = load_model()

st.title("Healthcare Risk Stratification (demo)")
st.caption(
    "Estimates whether a patient's outcome will be Complicated or Deceased, "
    "using age and abnormal lab count (information available at admission). "
    "Trained on synthetic data. Not for clinical use."
)

age = st.number_input("Age", min_value=0, max_value=120, value=60)
abnormal_lab_count = st.number_input(
    "Abnormal lab count",
    min_value=0,
    max_value=10,
    value=0,
    help="Number of results outside the rules: Blood Sugar > 120, Cholesterol > 200, Hemoglobin < 13.",
)

if st.button("Predict"):
    # Column names and order must match what the model was trained on in the notebook.
    input_data = pd.DataFrame([[age, abnormal_lab_count]], columns=["Age", "AbnormalLabCount"])
    probability = float(model.predict_proba(input_data)[0][1])
    label = "Higher risk" if probability >= 0.5 else "Lower risk"

    st.write(f"**{label}**")
    st.write(f"Estimated probability of a complicated or fatal outcome: {probability:.0%}")
    st.caption(
        "This is a weak model (AUC about 0.65). It is class-weighted to catch more adverse cases, "
        "so its probabilities run higher than the true base rate of about 25%, and it raises many false alarms."
    )
