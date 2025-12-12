-------------------------------------------------------------------------------------
Hi there!
Here is 2 "loop" scripts for pdf compression, one for all files in target dir,
second for each file. The first approach just compresses all files recursively. It
accepts directory with pdf files and value for compression. Returns-zip archive with
compressed files.
The second one is interactive terminal program, that accepts just directory. When process
started it asks value for compression of each file, compresses it, opens for a 1.5sec to 
see what we get, closes and asks about quality acceptance. If not ok-input new value and 
get through the process again until quality will be accepted. When compression is done zip 
archive will be created. This approach provides more accurate results.
Both scripts in the end asks about sending resulting archive to email that you need to provide.
-------------------------------------------------------------------------------------
Here are trees that represents the logic of calls, to enhance visual understanding 
of hierarchy.

pdf_compress_batch_loop.sh
  replace_symbols_batch.sh  (sources_and_elfs/replace_symbols.c)
  pdf_compress_batch.sh     (ghostscript)
  cut_postfix_batch.sh      (sources_and_elfs/cut_postfix.c)
  send_message.sh           (mutt)

pdf_compress_iterative_loop.sh
  replace_symbols_batch.sh  (sources_and_elfs/replace_symbols.c)
  pdf_compress_iterative.sh (ghostscript)
  cut_postfix_batch.sh      (sources_and_elfs/cut_postfix.c)
  send_message.sh           (mutt)
-------------------------------------------------------------------------------------
Now lets talk about how to make them work.
1) Download repository and move it to directory you like. (/usr/local/scripts/ in my case) 
2) Adjust "PLACE" variable with full path of that directory in "loop" scripts.
3) Adjust "TO" variable in "send_message.sh" script with email that you will send archive to.
4) Install "ghostscript" for pdf compression.
	sudo apt-get install ghostscript
5) Write simple functions in "~/.bashrc" file, for easier calling.
	batch_compression() {
		local LOOP="<full path of batch loop script>"
		"$LOOP" "$1" "$2"
	} 
	iterative_compression() {
		local LOOP="<full path of iterative loop script>"
		"$LOOP" "$1"
	}
6) Install mutt and configure muttrc file for sending message (optional)
	sudo apt-get install mutt
-------------------------------------------------------------------------------------
After all steps done you can call "loop" scripts from command line like this.
	batch_compression DIRECTORY_WITH_FILES 90
	iterative_compression DIRECTORY_WITH_FILES 
-------------------------------------------------------------------------------------

Yours sincerely,
William
