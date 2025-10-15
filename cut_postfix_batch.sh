#! /bin/bash

if [[ "$#" -ne 1 ]]; then
	echo "---Error (cut_postfix.sh): Provide Dir. Exiting."
	exit 1
else
	TARGET_DIR="$1"
fi

if [[ ! -e "$CUT_ELF_exported" ]]; then
	echo "---Error (cut_postfix.sh): 'c' source file for replacing symbols was not found. Exiting."
	exit 1
fi

cd "$TARGET_DIR" || { echo "---Error (cut_postfix.sh): Can't cd into target dir." ; exit 1 ; }

echo "---Cuting out postfix '_[compressed]'." > /dev/null
echo "---Processing directory: "$TARGET_DIR"" > /dev/null

mapfile -d $'\0' files_array< <(find . -depth -mindepth 1 -type f -name "*compressed*" -print0)
for file in "${files_array[@]}"; do
#----------------------------------------------------------------------------------------------
	"$CUT_ELF_exported" "$file"
	if [[ $? -ne 0 ]]; then
		echo "---Error (cut_postfix.sh): Something went wrong during cuting postfix in filenames. Exiting."
		exit 1
	fi
#----------------------------------------------------------------------------------------------
done

error_count="$(cat "$LOG_exported" | grep "Error*" | wc -l)"
if [[ "$error_count" -ne 0 ]]; then
	echo "---Exiting script because of "$error_count" errors while cuting postfix (in source file)"
	exit 1
else
	echo "------No errors :)" > /dev/null
fi
