#!/bin/bash

case $1 in
    --create)
        # placeholder
        echo create
    ;;
    
    --delete)
        # maybe check command shape here, if bad throw simple echo and return
        echo delete
    ;;

    *)
        echo Please ipnut a valid command. Run '--help' to see a list of valid commands
    ;;
esac
