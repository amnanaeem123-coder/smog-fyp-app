from flask import Flask, jsonify, request
from flask_cors import CORS
import joblib
import pandas as pd
import numpy as np

app = Flask(__name__)
CORS(app)

# Load XGBoost model
model = joblib.load(r"C:\Users\Admin\OneDrive\Desktop\FYP_Dataset\xgb_model_v2.pkl")

# Risk classification function
def classify_risk(visibility):
    if visibility < 0.5:
        return "CRITICAL", "Motorway Closure Required"
    elif visibility < 2.0:
        return "HIGH", "Speed Limit 40 km/h — Fog Lights Required"
    elif visibility < 5.0:
        return "MODERATE", "Speed Limit 60 km/h — Caution Required"
    elif visibility < 10.0:
        return "LOW", "Speed Limit 80 km/h — Drive Carefully"
    else:
        return "SAFE", "Normal Operations"

@app.route('/health', methods=['GET'])
def health():
    return jsonify({'status': 'API is running!'})

@app.route('/predict', methods=['POST'])
def predict():
    try:
        data = request.json
        features = pd.DataFrame([data])
        predicted_visibility = float(model.predict(features)[0])
        risk, recommendation = classify_risk(predicted_visibility)
        return jsonify({
            'predicted_visibility': round(predicted_visibility, 2),
            'risk_level': risk,
            'recommendation': recommendation,
            'status': 'success'
        })
    except Exception as e:
        return jsonify({'error': str(e), 'status': 'error'}), 400

@app.route('/latest_risk', methods=['GET'])
def latest_risk():
    try:
        df = pd.read_csv(
            r"C:\Users\Admin\OneDrive\Desktop\FYP_Dataset\master_dataset_with_risk.csv"
        )
        df['datetime'] = pd.to_datetime(df['datetime'])

        city_cols = ['city_Faisalabad', 'city_Islamabad', 'city_Lahore', 'city_Multan']
        df['city_name'] = df[city_cols].idxmax(axis=1).str.replace('city_', '', regex=False)

        latest = df.sort_values('datetime').groupby('city_name').last().reset_index()

        result = []
        for _, row in latest.iterrows():
            result.append({
                'city': str(row['city_name']),
                'predicted_visibility': round(float(row['predicted_visibility']), 2),
                'risk_level': str(row['predicted_risk_v2']),
                'recommendation': str(row['predicted_recommendation']),
                'datetime': str(row['datetime'])
            })

        return jsonify({'cities': result, 'status': 'success'})

    except Exception as e:
        return jsonify({'error': str(e), 'status': 'error'}), 400

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)