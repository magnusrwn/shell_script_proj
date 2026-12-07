#!/bin/bash

source ./delete/main.sh
source ./update/main.sh
source ./scheduling.sh

DATA_DIR=~/Desktop/shell-data
case $1 in
    --create)
        # placeholder
        echo create
    ;;
    
    --delete)
        # verification for command: length
        delete "${@:2}"
    ;;

    --update)
        update "${@:2}"
    ;;

    --search)
        # 
        sync_recurring

        # Nairn: search func
    ;;

    *)
        echo Please ipnut a valid command. Run '--help' to see a list of valid commands
    ;;
esac
