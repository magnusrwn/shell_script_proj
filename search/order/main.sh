function order_search(){
    if [[ ${SEARCH["order"]} == "descending" ]]; then
    # descending
    rev $TMP | cat > $TMP
    fi
}