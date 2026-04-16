# ---- ADMM iterations -----------------------------------------------
OUTER_ITERS=30
INNER_ITERS=20

# ---- Sparse matrix storage formats ------------------------
FORMATS=(CSR CSC COO BSR BELL Our_BELL)

# ---- Cumulative offline optimization steps ----------------
OPT_STEPS=(
    vanilla_baseline
    col_hilbert
    col_hilbert_row_hilbert
    col_hilbert_row_batch
    col_hilbert_row_batch_bell_reorder
)

# ---- Runtime-breakdown formats ----------------------------
BREAKDOWN_FORMATS=(CSR Our_BELL)

# ---- Batch-size sweep for pipeline trade-off ---------------
BATCH_SIZES=(16 32 48 64 80 96 112 128 144 160 176 192)

# ---- Sparse-view acquisition percentages ---------------------------
VIEW_PCT_DEFAULT=50
VIEW_PCTS=(100 95 90 85 80 75 70 65 60 55 50)
VIEW_PCTS_KEY=(100 75 50)

# ---- Reconstruction methods --------------------------------
METHODS=(fbp cgls_l2 admm_tv)
get_bin() {
    case "$1" in
        fbp)     echo sparct_fbp ;;
        cgls_l2) echo sparct_cgls ;;
        admm_tv) echo sparct_admm ;;
    esac
}

# ---- Per-dataset preferred batch size ------------------------------
get_batch_size() {
    case "$1" in
        D1) echo 192 ;;
        D2) echo 192 ;;
        D3) echo 8 ;;
        *) echo 64 ;;
    esac
}

# ---- Per-dataset default sparse format -----------------------------
get_default_format() {
    case "$1" in
        D1|D2) echo our_bell ;;
        D3) echo csr ;;
    esac
}

# ---- Per-dataset projection batching for extrapolated total -------
get_n_batch() {
    case "$1" in
        D1) echo 1 ;;
        D2) echo 39 ;;
        D3) echo 1820 ;;
    esac
}
