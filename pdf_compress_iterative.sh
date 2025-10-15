#!/bin/bash

# This one is just implementation of compressing one file. Argument 'filename' it gets
# from 'loop' script, so we dont need pass it by ourselves.

# If no arguments provided-exit.
if [ "$#" -eq 0 ]; then
	echo "---Error (pdf_iter): No provided arguments for 'ITERATIVE' compression. Exiting."
	exit 1
fi

# Set variables for using them as aliases
filename="$1"
name="${filename%.*}"
OUTPUT=""$name"_[compressed].pdf"

# Define function that will accept integer value for compression
func_pdfcompress() {
	gs -q -dNOPAUSE -dBATCH -dSAFER -sDEVICE=pdfwrite -dCompatibilityLevel=1.4 -dPDFSETTINGS=/screen -dEmbedAllFonts=true -dSubsetFonts=true -dColorImageDownsampleType=/Bicubic -dColorImageResolution=$num -dGrayImageResolution=$num -dMonoImageDownsampleType=/Bicubic -dMonoImageResolution=$num -sOutputFile="$OUTPUT" "$filename"
}

# Logs indicating start of process
echo "---Processing file:          "$filename""
sizebefore=$(du -h $filename | cut -f -1)
echo "---Size before compression:  $sizebefore"

# Read integer value for compression to pass it to 'func_pdfcompress'
read -r -p "---Value for compression:    " num
if ! [[ "$num" =~ ^[0-9]+$ ]]; then
	echo "---Invalid value, try again."
	exit 1
fi

if [[ "$num" -eq 0 ]]; then
	echo "------Input is '0', so ignoring compression for this file."
	exit 0;
fi

# Call 'func_pdfcompress'
func_pdfcompress "$filename" $num > /dev/null 2>&1
echo "------Compression done."

# Logs indicating end of process
sizeafter=$(du -h "$OUTPUT" | cut -f -1)
echo "---Size after compression:   $sizeafter"

# Open output file for checking quality acceptance (with 'evince' bydefault on my trixie os)
# Then, after some sleep close pdf viewer for us. 
open "$OUTPUT"
sleep 1.5 

# Get PID of viewer. If it closed in sleep duration by user then do nothing, otherwise
# kill the process to close viewer
PID=$(ps -Af | grep "evince" | grep -v "grep" | grep ".pdf" | awk '{print $2}')
# if error occured when executing (ps -Af...) then we cant find out PID, not good, but we continue.
if [[ $? != 0 ]]; then   
	echo "------Command that finds PID returned error."
elif [[ ! "$PID" ]]; then
	:
else 
	kill "$PID"
fi

# Read users input about acceptance (y/n/*), then sleep to be not so fast, for readability
read -r -n 1 -p "---Is quality acceptable?    " choice
#sleep 0.25
echo ""
case "$choice" in
# if quality is good, exit with 0, so parent script can finish execution of this one
	[yY])
#		sleep 0.25
		rm -f "$filename" || { echo "Can't rm init file.Bad call." ; }
		exit 0
		;;
# if quality is bad, then just remove output from current dir and exit with 1, so parent can 
# call this script again. Parents duty is to call this one until it exit with 0.
	[nN])
#		sleep 0.25
		echo "---Bad quality. Exiting the script."
		echo ""
		rm -f out*.pdf
		exit 2 
		;;
#if user input is invalid (not y/n) then exit the script and start again
	*)
#		sleep 0.25
		echo "---Invalid input. Exiting."
		echo ""
		rm -f out*.pdf
		exit 2
		;;
esac
