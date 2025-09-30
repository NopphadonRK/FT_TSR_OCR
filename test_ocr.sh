#!/bin/bash

# Define paths
TEST_DIR="model_output/test_images"
MODEL_DIR="model_output"
OUTPUT_DIR="model_output/results"

# Create results directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Define the path to your result.txt file
RESULT_FILE="$TEST_DIR/result.txt"

# Get a list of all image files in the test directory
IMAGES=("$TEST_DIR"/*.jpg)
NUM_IMAGES=${#IMAGES[@]}
PROCESSED_COUNT=0

# Loop through each model
for MODEL in "tha_finetune" "tha"; do
    echo "================================================="
    echo "   Testing with model: $MODEL"
    echo "================================================="

    # Initialize error counters
    CORRECT_COUNT=0
    TOTAL_COUNT=0

    # Read the ground truth data
    while IFS= read -r line; do
        # Extract filename and ground truth text from the line
        FILENAME=$(echo "$line" | cut -d' ' -f1)
        TRUTH=$(echo "$line" | cut -d' ' -f2-)
        IMAGE_PATH="$TEST_DIR/$FILENAME"

        # Check if the image file exists
        if [ ! -f "$IMAGE_PATH" ]; then
            continue
        fi

        # Run OCR with the current model
        OCR_OUTPUT_PATH="$OUTPUT_DIR/ocr_result_${MODEL}_${FILENAME%.*}.txt"
        tesseract "$IMAGE_PATH" "$OCR_OUTPUT_PATH" -l "$MODEL" > /dev/null 2>&1

        # Read the OCR output and clean it up
        OCR_TEXT=$(cat "$OCR_OUTPUT_PATH".txt | tr -d '\n' | tr -d '[:space:]')
        TRUTH_CLEAN=$(echo "$TRUTH" | tr -d '[:space:]')
        
        # Compare and count
        if [ "$OCR_TEXT" = "$TRUTH_CLEAN" ]; then
            CORRECT_COUNT=$((CORRECT_COUNT + 1))
        fi
        TOTAL_COUNT=$((TOTAL_COUNT + 1))
        
        PROCESSED_COUNT=$((PROCESSED_COUNT + 1))
        
    done < "$RESULT_FILE"
    
    # Calculate and display accuracy
    if [ "$TOTAL_COUNT" -gt 0 ]; then
        ACCURACY=$(awk "BEGIN { print ($CORRECT_COUNT/$TOTAL_COUNT) * 100 }")
        echo "Accuracy for model $MODEL: $ACCURACY% ($CORRECT_COUNT / $TOTAL_COUNT)"
    else
        echo "No images processed."
    fi
    echo
done