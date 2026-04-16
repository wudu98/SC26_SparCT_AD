#!/bin/bash
#$ -cwd
#$ -N sv_D1_32
#$ -l node_f=8
#$ -l h_rt=06:00:00
#$ -j y
#$ -V

set -e

module purge
module load cuda/12.8.0
module load openmpi/5.0.7

export OMPI_MCA_coll_tuned_use_dynamic_rules=1
export OMPI_MCA_coll_tuned_allreduce_algorithm=4

tmp=`dirname $0`
PROJECT_ROOT=`cd $tmp/../..; pwd`
cd ${PROJECT_ROOT}

source ${PROJECT_ROOT}/config/params.sh

GPUS_PER_NODE=4
N_NODES=8
MPI_PARALLEL=$(( N_NODES * GPUS_PER_NODE ))

RUN() {
    local tag="$1"; shift
    echo "============================================================"
    echo ">>> ${tag}"
    echo "============================================================"
    local tm0=$(date +%s)
    mpiexec -n ${MPI_PARALLEL} --map-by ppr:${GPUS_PER_NODE}:node "$@"
    local tm1=$(date +%s)
    echo "Elapsed (${tag}): $((tm1 - tm0)) s"
}

DATASET=D1
BATCH_SIZE=$(get_batch_size ${DATASET})
FORMAT=$(get_default_format ${DATASET})

for VIEW in "${VIEW_PCTS[@]}"; do
    RUN "ADMM" \
        ${PROJECT_ROOT}/build/sparct_admm \
        --config ${PROJECT_ROOT}/config/datasets.conf \
        --dataset ${DATASET} \
        --batch_size ${BATCH_SIZE} \
        --outer_iters ${OUTER_ITERS} \
        --inner_iters ${INNER_ITERS} \
        --format ${FORMAT} \
        --view_pct ${VIEW} \
        --report quality_runtime
done
