#!/bin/bash

source ./delete/main.sh
source ./update/main.sh
source ./create/main.sh
source ./search/main.sh

DATA_DIR=~/Desktop/shell-data
case $1 in
    --create)
        create "${@:2}"
    ;;
    
    --delete)
        # verification for command: length
        delete "${@:2}"
    ;;

    --update)
        update "${@:2}"
    ;;

    --search)
        search_todo "${@:2}"
    ;;

    *)
        echo Please ipnut a valid command. Run '--help' to see a list of valid commands
    ;;
esac
