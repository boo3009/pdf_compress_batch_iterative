#! /bin/bash

if [ "$#" -ne 0 ]; then
	ATTACHMENT=$1
else
	echo "---Error (bash,send): No rar archive provided to send via 'mutt'. Exiting."
	exit 1
fi

#=======================================================================================
# You need to insert your email below
TO="..."
#=======================================================================================

SUBJECT="Compressed pdf files archive: "$ATTACHMENT""
MSG=""$PLACE"messages_mutt/message.txt"
echo "---Sending archive: "$ATTACHMENT""
echo "---To: "$TO""
read -r -n 1 -p "---Shall we continue? " choice
case "$choice" in
	[yY])
		mutt -s "$SUBJECT" -a "$ATTACHMENT" -- "$TO" < "$MSG" > /dev/null 2>&1
		if [ $? -eq 0 ]; then
			echo "------Message with attachment was successfully sended to: "$TO""
		else
			echo "------Message is NOT sended. Maybe there's an error. Send manually if theres not."
		fi
		;;
	[nN])
		echo "---Got you, then send it manually. Exiting :("
		exit 0 
		;;
	 *)
		echo "---Invalid input. Send then manually. Exiting"
		exit 0 
		;;
esac
