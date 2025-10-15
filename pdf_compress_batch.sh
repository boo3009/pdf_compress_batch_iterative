#!/bin/bash

# This one is just implementation of compressing one file. Argument 'filename' it gets
# from 'loop' script, so we dont need pass it by ourselves.
# exit 0 if all good, exit 1 if we need to terminate execution of whole process, 
# exit 2 if some error occured, but we dont need to terminate whole process.

# If no arguments provided-exit.
if [ "$#" -ne 2 ]; then
	echo "---Error (batch): No provided arguments for 'BATCH' compression. Exiting."
	exit 1
fi

# Set variables for using them as aliases
filename="$1"
name="${filename%.*}"
OUTPUT=""$name"_[compressed].pdf"
num="$2"

# Define function that will accept integer value for compression
func_pdfcompress() {
	gs -q -dNOPAUSE -dBATCH -dSAFER -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 -dPDFSETTINGS=/screen -dEmbedAllFonts=true -dSubsetFonts=true -dColorImageDownsampleType=/Bicubic -dColorImageResolution=$num -dGrayImageResolution=$num -dMonoImageDownsampleType=/Bicubic -dMonoImageResolution=$num -sOutputFile="$OUTPUT" "$filename"
}

# Call 'func_pdfcompress'
echo "---Compression of file:   $filename"
func_pdfcompress "$filename" $num > /dev/null 2>&1
if [[ $? -eq 0 ]]; then
	rm -f "$filename" || { echo "Can't rm init file.Bad call." ; }
	exit 0
else
	if [[ -e "$OUTPUT" ]]; then
		rm -f "$OUTPUT" || { echo "Can't rm output file.Bad call." ; }
	fi
	exit 2
fi
