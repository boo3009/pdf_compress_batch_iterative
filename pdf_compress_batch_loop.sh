#! /bin/bash

# This one is for batch purposes, so we'll process all files at a time.
# Just pass a directory to script and value for compression. 

#===========================================================================================
# SET 'PLACE' WITH FULL PATH WHERE SCRIPTS PLACED.
export PLACE="..."
#===========================================================================================


# Define colors for 'Ok'
YELLOW='\e[32m'
RESET='\e[0m'

# Define variables with scripts and progs
COMPRESS=""$PLACE"pdf_compress_batch.sh"
REPLACE=""$PLACE"replace_symbols_batch.sh"
CUT=""$PLACE"cut_postfix_batch.sh"
SEND=""$PLACE"send_message.sh"
C_REPLACE=""$PLACE"sources_and_elfs/replace_symbols.c"
C_CUT=""$PLACE"sources_and_elfs/cut_postfix.c"
LOG_DIR=""$PLACE"logs/"

SYMBOL_SPACE="spaces"
SYMBOL_UNDERSCORE="underscores"
export LOG_exported="LOGS.log"

# If no arguments provided-exit.
if [[ "$#" -ne 2 ]]; then
	echo "---Error (pdf_compress_batch.sh): No provided arguments for 'BATCH' compression. Exiting."
	exit 1
fi

# Check if passed directory exists.
if [[ ! -d "$1" ]]; then
	echo "---Error (pdf_compress_batch.sh): No such directory. Exiting."
	exit 1
fi

# If provided num is invalid-exit. If num is zero, then just exit (with 0 status).
num="$2"
if ! [[ "$num" =~ ^[0-9]+$ ]]; then
	echo "---Invalid value for compression. Exiting."
	exit 1
fi

if [[ "$num" -eq 0 ]]; then
	echo "------Input is '0', so compression dont needed. Exiting."
	exit 0;
fi

# Check existence of all elfs and scripts. 
if [[ ! -e "$COMPRESS" ]]; then
	echo "---Error (pdf_compress_batch.sh): Script for iterative compression was not found. Exiting."
	exit 1
fi
if [[ ! -e "$REPLACE" ]]; then
	echo "---Error (pdf_compress_batch.sh): Script for replacing symbols was not found. Exiting."
	exit 1
fi
if [[ ! -e "$CUT" ]]; then
	echo "---Error (pdf_compress_batch.sh): Script for cuting out postfix was not found. Exiting."
	exit 1
fi
if [[ ! -e "$SEND" ]]; then
	echo "---Error (pdf_compress_batch.sh): Script for sending mail was not found. Exiting."
	exit 1
fi
if [[ ! -e "$C_REPLACE" ]]; then
	echo "---Error (pdf_compress_batch.sh): 'c' source file for replacing symbols was not found. Exiting."
	exit 1
fi
if [[ ! -e "$C_CUT" ]]; then
	echo "---Error (pdf_compress_batch.sh): 'c' source file for cutting postfix was not found. Exiting."
	exit 1
fi

# Compile 'c' sources.
REPLACE_ELF_exported="${C_REPLACE%.c}"
gcc -Wall -g "$C_REPLACE" -o "$REPLACE_ELF_exported"
if [[ $? -ne 0 ]]; then
	echo "---Error (pdf_compress_batch.sh): 'c' source for replacing symbols is not compiled. Exiting."
	exit 1
fi
CUT_ELF_exported="${C_CUT%.c}"
gcc -Wall -g "$C_CUT" -o "$CUT_ELF_exported"
if [[ $? -ne 0 ]]; then
	echo "---Error (pdf_compress_batch.sh): 'c' source for cuting postfix is not compiled. Exiting."
	exit 1
fi
export REPLACE_ELF_exported 
export CUT_ELF_exported

# Cut out '.rar' from archive to get resulting dirname. cd into it.
dir="$1"
size_dir=$(du -sh "$dir" | awk '{print $1}')
cd "$dir" > /dev/null || { echo "---Error (pdf_compress_batch.sh): Can't cd into target dir." ; exit 1; }

# Remove '.db' files, we dont need them. Windows archives may include them.
find . -type f -name "*.db" -delete

# At first we need to replace spaces with underscores. Script will cd in 'dir' start replacing.
echo "======================================REPLACING SPACES=========================================" >> "$LOG_exported"
echo "" >> "$LOG_exported"
#----------------------------------------------------------------------------------------
"$REPLACE" "." "$SYMBOL_SPACE"
if [[ $? -ne 0 ]]; then
	echo "---Error (pdf_compress_batch.sh): Something went wrong during replacing symbols in filenames. Exiting."
	exit 1
fi
#----------------------------------------------------------------------------------------
echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 1. Replace spaces."
echo ""
sleep 1

raw_count="$(find . -depth -mindepth 1 -type f -name "*.pdf" | wc -l)"
compressed_count=0
mapfile -d $'\0' files_array< <(find . -depth -mindepth 1 -type f -name "*.pdf" -print0) 
for file in "${files_array[@]}"; do
	if [[ -f "$file" ]]; then
#----------------------------------------------------------------------------------------
		"$COMPRESS" "$file" "$num"
		CHILD_STATUS=$?
		if [[ "$CHILD_STATUS" -eq 0 ]]; then
			((compressed_count++))
		else
			echo "---Error (pdf_compress_batch.sh): Something wrong with compression of file: "$file""
		fi
#----------------------------------------------------------------------------------------
#		sleep 1 
  else
		echo "---Error (pdf_compress_batch.sh): Input from 'find' is not a file. Exiting."
		exit 1
	fi
done
echo "--------------($compressed_count/$raw_count)----------------"
echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 2. Compress '.pdf' files."

echo "======================================CUTING POSTFIX=========================================" >> "$LOG_exported"
echo "" >> "$LOG_exported"

# Cut out postfix from filenames.
#----------------------------------------------------------------------------------------
"$CUT" "." 
if [[ $? -ne 0 ]]; then
	echo "---Error (pdf_compress_batch.sh): Something went wrong during replacing symbols in filenames. Exiting."
	exit 1
fi
#----------------------------------------------------------------------------------------

echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 3. Cuting out postfix."

echo "======================================REPLACING UNDERSCORES=========================================" >> "$LOG_exported"
echo "" >> "$LOG_exported"

# Then lets replace underscores with spaces.
#----------------------------------------------------------------------------------------
"$REPLACE" "." "$SYMBOL_UNDERSCORE"
if [[ $? -ne 0 ]]; then
	echo "---Error (pdf_compress_batch.sh): Something went wrong during replacing symbols in filenames. Exiting."
	exit 1
fi
#----------------------------------------------------------------------------------------
echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 4. Replace underscores."

# Move log file to logs dir (correct for your logs dir)
mv "$LOG_exported" "$LOG_DIR" || { echo "Can't move LOG file, move it manually if needed." ; }

ZIP_COMPRESSED="$dir"_[compressed].zip
if [[ -e "$ZIP_COMPRESSED" ]]; then 
	rm -f "$ZIP_COMPRESSED"
fi

zip -q -r ../"$ZIP_COMPRESSED" * > /dev/null
if [[ ! -f "../"$ZIP_COMPRESSED""  ]]; then
	echo "---Zip archive is NOT created. Exiting."
	exit 1
else
	echo "---Zip archive created." > /dev/null
fi
echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 5. Archive resulting files."
echo ""

# Lets get back to initial dir (where archive was downloaded)
cd - > /dev/null || { echo "---Error (pdf_compress_batch.sh): Can't cd back." ; exit 1; }

echo "---Size of not compressed files: "$size_dir""
size_comp=$(du -sh "$dir" | awk '{print $1}')
echo "---Size of compressed files:     "$size_comp""

echo ""
sleep 2
#----------------------------------------------------------------------------------------
"$SEND"	"$ZIP_COMPRESSED" 
if [[ $? -ne 0 ]]; then
	echo "---Error (pdf_compress_batch.sh): Something went wrong during replacing symbols in filenames. Exiting."
	exit 1
fi
#----------------------------------------------------------------------------------------
echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 6. Sending resulting archive."

# Remove dir (optional)
rm -rf "$dir" || { echo "---Can't rm dir." ; exit 1 ;  }
# If not remove, then rename (optional)
#mv "$dir" "$dir"_[compressed]

echo ""
echo -e "---[ ${YELLOW}OK${RESET} ] Step 7. Clean up things."
echo ""
