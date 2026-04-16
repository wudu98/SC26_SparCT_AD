#!/bin/bash
#$ -cwd
#$ -N pipe_128
#$ -l node_f=32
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
N_NODES=32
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

DATASET=D2

for BS in "${BATCH_SIZES[@]}"; do
    RUN "ADMM" \
        ${PROJECT_ROOT}/build/sparct_admm \
        --config ${PROJECT_ROOT}/config/datasets.conf \
        --dataset ${DATASET} \
        --batch_size ${BS} \
        --outer_iters ${OUTER_ITERS} \
        --inner_iters ${INNER_ITERS} \
        --format our_bell \
        --view_pct ${VIEW_PCT_DEFAULT} \
        --enable_pipeline auto \
        --report time_breakdown
done
