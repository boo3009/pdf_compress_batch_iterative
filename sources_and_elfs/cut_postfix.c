#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#define POSTFIX "_[compressed]"
#define POSTFIX_LEN 13
#define EXTENSION ".pdf"
#define EXTENSION_LEN 4

//---We need to cut out postfix from 'file_[compressed].pdf' and get 'file.pdf'
char* cut_postfix(char *oldname, bool *malloced) {
	char *last_underscore=NULL;
	char *last_dot=NULL;
	char *end=oldname;
	for(;*end!='\0';++end) {
		if(*end=='_')
			last_underscore=end;
	}
	last_dot=end-EXTENSION_LEN;
	int len=end-oldname-POSTFIX_LEN+1;
	char *newname=malloc(len);
	if(!newname) {
		printf("---Error (main, cut): Malloc returned NULL', heap issue. Terminating execution.\n");
		return NULL;
	}
	int i=0;
	for(char *tmp=oldname;tmp!=end;++tmp) {
		if(tmp<last_underscore) {
			newname[i]=*tmp;	
			++i;
			continue;
		}
		if(tmp<last_dot)
			continue;
		newname[i]=*tmp;
		++i;
	}
	newname[i]='\0';
	*malloced=true;
	return newname;
}

int main(int argc, char **argv) {
	if(argc!=2) {
		printf("---Error (main, cut): Name not provided. Terminating execution\n");
		return 1;
	}
//---If argument was passed then create '.log' file at first and redirect to it 'stdout'.
	FILE *log=freopen("LOGS.log","a",stdout);
	if(!log)
		printf("---Log file is not created, anyway.\n");
	char *oldname=*(argv+1);
	printf("---Cuting postfix for:   %s\n",oldname);
	printf("---File or directory before cuting postfix:   %s\n",oldname);
	bool malloced=false;
 	char *newname=NULL;
	newname=cut_postfix(oldname,&malloced);
	if(!newname) {
		printf("---Error (main, cut): Cuting function returned 'NULL', heap issue. Terminating execution.\n");
		return 1;
	}
//---Rename file or dir if malloced, cause it means that name was changed. If its not-do nothing.
	if(malloced) {
		if(rename(oldname,newname)!=0) {
			printf("---Error (main, cut): File or directory was NOT renamed. Terminating execution.\n");
			return 1;
		}
		printf("---File or directory after cuting postfix:    %s\n\n",newname);
		free(newname);
		newname=NULL;
	} else
		printf("---No need to rename, dont found symbols: %s\n\n",oldname);
	fclose(log);
	return 0;
}
