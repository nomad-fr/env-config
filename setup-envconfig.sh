#!/bin/bash

if [ ! -d $HOME/env-config-back ]
then
    mkdir $HOME/env-config-back
fi

for file in .bash_aliases .bash_logout .bashrc .emacs .tmux.conf
do
    
    if [ -f $HOME/$file ]
    then
	echo 'file exist'	
    fi
    
    if [ -h $HOME/$file ]
    then
	echo 'link exist'	
    fi
    
done

