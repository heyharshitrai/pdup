#!/bin/bash

# --- Configuration ---

# Replace "YOUR_API_KEY_HERE" with your actual PixelDrain API key.
API_KEY="YOUR_API_KEY_HERE"

API_URL="https://pixeldrain.com/api/file"
# ---------------------

# Get the file path from the first argument
FILE_PATH="$1"

# --- Validations ---

# Check if an argument was provided
if [ -z "$FILE_PATH" ]; then
  echo "Error: No file specified."
  echo "Usage: $0 /path/to/your/file"
  exit 1
fi

# Check if the file actually exists
if [ ! -f "$FILE_PATH" ]; then
  echo "Error: File not found at '$FILE_PATH'"
  exit 1
fi

# Check if 'curl' is installed
if ! command -v curl &> /dev/null; then
  echo "Error: 'curl' is not installed. Please install it to continue."
  exit 1
fi

# Check if 'jq' is installed (for parsing the JSON response)
if ! command -v jq &> /dev/null; then
  echo "Error: 'jq' is not installed. It's required to parse the response."
  echo "On Debian/Ubuntu: sudo apt install jq"
  echo "On macOS (Homebrew): brew install jq"
  exit 1
fi

# --- Upload Process ---

echo "Uploading '$FILE_PATH' to PixelDrain..."


RESPONSE_JSON=$(curl -X POST \
                     -u ":$API_KEY" \
                     -F "file=@$FILE_PATH" \
                     $API_URL)

# Check if the upload was successful
SUCCESS=$(echo "$RESPONSE_JSON" | jq -r '.success')

if [ "$SUCCESS" == "true" ]; then
  # Get the file ID and build the URL
  FILE_ID=$(echo "$RESPONSE_JSON" | jq -r '.id')
  FILE_URL="https://pixeldrain.com/u/$FILE_ID"
  
  echo # Add a newline for cleaner output after the progress bar
  echo "✅ Upload successful!"
  echo "   URL: $FILE_URL"
else
  # Print the error message from the API
  ERROR_MSG=$(echo "$RESPONSE_JSON" | jq -r '.message')
  echo # Add a newline for cleaner output after the progress bar
  echo "❌ Upload failed: $ERROR_MSG"
  exit 1
fi
