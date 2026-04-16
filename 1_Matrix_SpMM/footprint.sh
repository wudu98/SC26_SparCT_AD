#!/bin/bash
#$ -cwd
#$ -N footprint
#$ -l node_f=32
#$ -l h_rt=02:00:00
#$ -j y
#$ -V
set -e

module purge
module load cuda/12.8.0
module load openmpi/5.0.7

export OMPI_MCA_coll_tuned_use_dynamic_rules=1
export OMPI_MCA_coll_tuned_allreduce_algorithm=4

tmp=`dirname $0`
PROJECT_ROOT=`cd $tmp/..; pwd`
cd ${PROJECT_ROOT}

source ${PROJECT_ROOT}/config/params.sh

GPUS_PER_NODE=4

RUN() {
    local tag="$1"; local np="$2"; shift 2
    echo "============================================================"
    echo ">>> ${tag} (np=${np})"
    echo "============================================================"
    local tm0=$(date +%s)
    mpiexec -n ${np} --map-by ppr:${GPUS_PER_NODE}:node "$@"
    local tm1=$(date +%s)
    echo "Elapsed (${tag}): $((tm1 - tm0)) s"
}

get_np() { case "$1" in D1) echo 32 ;; D2) echo 128 ;; D3) echo 256 ;; esac; }

for DATASET in D1 D2; do
    NP=$(get_np ${DATASET})
    BS=$( [ "${DATASET}" = "D1" ] && echo 192 || echo 64 )
    for FORMAT in "${FORMATS[@]}"; do
        RUN "ADMM" ${NP} \
            ${PROJECT_ROOT}/build/sparct_admm \
            --config ${PROJECT_ROOT}/config/datasets.conf \
            --dataset ${DATASET} \
            --format ${FORMAT} \
            --batch_size ${BS} \
            --view_pct ${VIEW_PCT_DEFAULT} \
            --report memory
    done
done
