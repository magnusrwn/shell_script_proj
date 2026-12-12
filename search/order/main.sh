function order_search(){
    if [[ ${SEARCH["order"]} == "descending" ]]; then
    # descending
    local TMP_TMP=$(mktemp)
    # reverse order with '-r'
    tail -r $TMP > $TMP_TMP && mv $TMP_TMP $TMP
    fi
}
