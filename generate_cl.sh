#!/bin/bash

# --- CONFIGURATION (UPDATE THESE LINES ONLY) ---
# NOTE: Replace 'YOUR_GEMINI_API_KEY_HERE' with your actual key.
GEMINI_API_KEY="AIzaSyAPXSb56yjWPMTesxb-sbCSv2gIloXx6IA"
MASTER_PROFILE_FILE="./master_profile.txt" # Path to the file containing your master profile

# --- SCRIPT LOGIC ---

# 1. Check if job description file path is provided
if [ -z "$1" ]; then
    echo "Usage: ./generate_cl.sh <path_to_job_description_file>"
    exit 1
fi

JOB_DESC_FILE="$1"

# 2. Check if the master profile file exists and read it
if [ ! -f "$MASTER_PROFILE_FILE" ]; then
    echo "Error: Master profile file not found at $MASTER_PROFILE_FILE"
    exit 1
fi

# Read the entire Master Profile file into a variable
MASTER_PROFILE=$(cat "$MASTER_PROFILE_FILE")
# Read the entire job description file into a variable
JOB_DESC=$(cat "$JOB_DESC_FILE")

# *** FIX START: JSON SANITIZATION ***
# Escape internal double quotes (") and replace newlines with spaces to ensure valid JSON string injection
SANITIZED_PROFILE=$(echo "$MASTER_PROFILE" | sed 's/"/\\"/g' | tr '\n' ' ')
SANITIZED_JOB_DESC=$(echo "$JOB_DESC" | sed 's/"/\\"/g' | tr '\n' ' ')

# Construct the full prompt using the sanitized variables
# Request a GERMAN cover letter, as most of your applications were in German.
PROMPT="DRAFT A HIGHLY TARGETED COVER LETTER IN GERMAN. Use the provided MASTER PROFILE to select and synthesize only the MOST RELEVANT skills to match the Job Description. Be professional and formal. JOB DESCRIPTION: $SANITIZED_JOB_DESC. MASTER PROFILE: $SANITIZED_PROFILE"
# *** FIX END ***

echo "--- Sending Request to Gemini API... ---"

# Send the request to the Gemini API
curl -s -X POST "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "contents": [
      {
        "parts": [
          { "text": "'"${PROMPT}"'" }
        ]
      }
    ],
    "generationConfig": {
      "temperature": 0.5
    }
  }' | jq -r '.candidates[0].content.parts[0].text'

echo "--- Cover Letter Generation Complete. ---"