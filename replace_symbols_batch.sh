#! /bin/bash

if [[ "$#" -ne 2 ]]; then
	echo "---Error (bash,replace): Provide Dir and Symbol.Exiting."
	exit 1
else
	TARGET_DIR="$1"
	SYMBOL="$2"
fi

if [[ ! -e "$REPLACE_ELF_exported" ]]; then
	echo "---Error (bash,replace): 'c' source file for replacing symbols was not found. Exiting."
	exit 1
fi

cd "$TARGET_DIR" || { echo "Can't cd into target dir. Exiting" ; exit 1 ; }

echo "---Replacing "$SYMBOL"" > /dev/null
echo "---Processing directory: "$TARGET_DIR"" > /dev/null

mapfile -d $'\0' dirs_array< <(find . -depth -mindepth 1 -type d -print0)
for dir in "${dirs_array[@]}"; do
	"$REPLACE_ELF_exported" "$dir" "$SYMBOL"
	if [[ $? -ne 0 ]]; then
		echo "---Error (bash,replace): Something went wrong during replacing symbols in dirnames. Exiting."
		exit 1
	fi
done

mapfile -d $'\0' files_array< <(find . -depth -mindepth 1 -type f -name "*.pdf" -print0)
for file in "${files_array[@]}"; do
	"$REPLACE_ELF_exported" "$file" "$SYMBOL"
	if [[ $? -ne 0 ]]; then
		echo "---Error (bash,replace): Something went wrong during replacing symbols in filenames. Exiting."
		exit 1
	fi
done

error_count="$(cat "$LOG_exported" | grep "Error*" | wc -l)"
if [[ "$error_count" -ne 0 ]]; then
	echo "---Exiting script because of "$error_count" errors while replacing symbols (in source file)"
	exit 1
else
	echo "------No errors :)" > /dev/null
fi
