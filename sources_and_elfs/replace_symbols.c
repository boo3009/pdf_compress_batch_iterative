#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

//---check if filename is dirname or actual file name (.pdf fex)
int isDir(const char *filename) {
	struct stat statbuf;
	if(stat(filename,&statbuf)!=0)
		return 0;
	return S_ISDIR(statbuf.st_mode);	
}

//---if we deal with dir, we get leafes in input, and then the parents, so in every iteration
//---we need just to replace symbols after last '/'. So dont pass dirname with '/' at the end.
char *replace_symbol_dir(char *oldname,bool *malloced,char SEARCH_CHAR,char REPLACE_CHAR) {
	bool haveSymbol=false;
	char *last_slash=NULL; //---haveSpaces->haveSymbol
	char *symbol=NULL;   //---space->symbol
	char *end=oldname;
	for(;*end!='\0';++end) { 
		if(*end=='/')
			last_slash=end;
		if(*end==SEARCH_CHAR)
			symbol=end;
	}

//---if last slash at the end of the name, then we call this prog out of target_dir ('my dir/')
//---in that case we need to replace before it and not include '/' in resulting name. 
	if(last_slash==end-1) {
//---we need to not include last '/', thats why we dont do '+1' to len, and 'tmp!=end-1' in 'for' loop.
		int len=end-oldname;
		char *newname=malloc(len);
		if(!newname) {
			printf("---Error (main, replace): Malloc returned NULL', heap issue. Terminating execution.\n");
			return NULL;
		}
		int i=0;
		for(char *tmp=oldname;tmp!=end-1;++tmp,++i) {
			if(*tmp==SEARCH_CHAR) {
				newname[i]=REPLACE_CHAR;
				continue;		
			}
			newname[i]=*tmp;
		}
		newname[i]='\0';
		*malloced=true;
		return newname;
	}

//---if we find last_slash and symbols we check if symbols was found after last slash. if yes-set haveSpaces true.
//---we dont care whats before last_slash, so even if symbols found there-we dont set haveSpaces to true. 
	if(last_slash && symbol) {
		if(symbol>last_slash)
			haveSymbol=true;
	}
//---if there is no symbol (space or underscore) fex in '.' and '..' or no symbols after last slash, then return 'oldname'.
	if(!haveSymbol)
		return oldname;
//---now we can get length of dynamic array and call malloc. If it returned NULL, then error occured. 
	int len=end-oldname+1;
	char *newname=malloc(len);
	if(!newname) {
		printf("---Error (main, replace): Malloc returned NULL', heap issue. Terminating execution.\n");
		return NULL;
	}
//---if malloc returned valid address we fill out the 'newname' with only last section after '/' modified.
	int i=0;
	for(char *tmp=oldname;tmp!=end;++tmp,++i) {				
		if(tmp<last_slash) {
			newname[i]=*tmp;
			continue;
		}
		if(*tmp==SEARCH_CHAR) {
			newname[i]=REPLACE_CHAR;
			continue;
		}
		newname[i]=*tmp;
	}
	newname[i]='\0';
//---for better visual i placed setting of '*malloced' just before returning malloced 'newname'.	
	*malloced=true;
	return newname;
}

//---we dont care about slashes and symbols in dirnames before filename in paths, cause they're already
//---processed for us in parent script. We need to take care of symbols in actual filenames.
char* replace_symbol_file(char *oldname,bool *malloced,char SEARCH_CHAR,char REPLACE_CHAR) {
//---Get information about length of 'oldname' and by the way find symbols.
	bool haveSymbol=false;
	char *end=oldname;
	for(;*end!='\0';++end) { 
		if(*end==SEARCH_CHAR)
			haveSymbol=true;
	}
//---If no symbols, then return 'oldname'. No need of renaming.
	if(!haveSymbol)
		return oldname;
//---Allocate array on heap for 'newname'.
	int len=end-oldname+1;
	char *newname=malloc(len);
	if(!newname) {
		printf("---Error (main, replace): Malloc returned NULL', heap issue. Terminating execution.\n");
		return NULL;
	}
//---Fill 'newname' and replace symbols during it. Dont forget about terminating zero.
	int i=0;
	for(char *tmp=oldname;tmp!=end;++tmp,++i) {
		if(*tmp==SEARCH_CHAR) {
			newname[i]=REPLACE_CHAR;
			continue;
		}
		newname[i]=*tmp;
	}
	newname[i]='\0';
//---for better visual i placed setting of '*malloced' just before returning malloced 'newname'.	
	*malloced=true;
	return newname;
}

int main(int argc, char **argv) {
//---Check arguments count, if '1' then file or dir not provided. So terminate.
	if(argc!=3) {
		printf("---Error (main, replace): Name and SYMBOL not provided. Terminating execution\n");
		return 1;
	}
//---If argument was passed then create '.log' file at first and redirect to it 'stdout'.
	FILE *log=freopen("LOGS.log","a",stdout);
	if(!log)
		printf("---Log file is not created, anyway.\n");
//---Get the oldname and try to get newname.
	char *oldname=*(argv+1);
//---Get the SYMBOL from command line.
	char *symbol=*(argv+2);
	char SEARCH_CHAR;
	char REPLACE_CHAR;
	if(*symbol=='s') {
		SEARCH_CHAR=' ';
		REPLACE_CHAR='_';
	}
	if(*symbol=='u') {
		SEARCH_CHAR='_';
		REPLACE_CHAR=' ';
	}
//---Start replacing.
	printf("---Replacing symbols for:   %s\n",oldname);
	printf("---File or directory before replacing symbols:   %s\n",oldname);
	bool malloced=false;
	char *newname=NULL;
	if(isDir(oldname))
		newname=replace_symbol_dir(oldname,&malloced,SEARCH_CHAR,REPLACE_CHAR);
	else
		newname=replace_symbol_file(oldname,&malloced,SEARCH_CHAR,REPLACE_CHAR);
	if(!newname) {
		printf("---Error (main, replace): Replacing function returned 'NULL', heap issue. Terminating execution.\n");
		return 1;
	}
//---Rename file or dir if malloced, cause it means that name was changed. If its not-do nothing.
	if(malloced) {
		if(rename(oldname,newname)!=0) {
			printf("---Error (main, replace): File or directory was NOT renamed. Terminating execution.\n");
			return 1;
		}
		printf("---File or directory after replacing symbols:    %s\n\n",newname);
		free(newname);
		newname=NULL;
	} else
		printf("---No need to rename, dont found symbols: %s\n\n",oldname);
	fclose(log);
	return 0;
}
