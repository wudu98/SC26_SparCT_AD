# SC26_SparCT_AD
This is the repository for the SC26 SparCT Artifact Description.

SparCT is a holistic framework that unifies physics-driven modeling with system-level optimization for efficient sparse-view iterative reconstruction (IR). It enables trading compute for scan time to alleviate months-long beamtime backlogs at high-energy synchrotron facilities.

## Repository Structure
Each sweep script reads its experiment knobs from `config/params.sh` and loops over all relevant configurations.

```
SC26_SparCT_AD/
├── 1_Matrix_SpMM/
│   └── footprint.sh 
├── 2_Distributed_ADMM/
│   ├── batch_size/
│   │   ├── batch_pipeline_128GPU.sh
│   │   └── batch_pipeline_256GPU.sh
│   ├── strong_scaling/
│   │   ├── D1_{32,64,128,256}GPU.sh 
│   │   ├── D2_{128,256}GPU.sh
│   │   └── D3_256GPU.sh 
│   └── sparity/
│       ├── sparse_view_D1_32GPU.sh 
│       └── sparse_view_D2_256GPU.sh 
├── config/
│   ├── datasets.conf   # dataset metadata (Pn, Dc, Dr, resolution)
│   └── params.sh       # unified experiment knobs (sourced by every script)
└── README.md
```

## Description

This repository is organized into two main modules, aligned with the two computational artifacts:

- **1_Matrix_SpMM**: Offline system matrix preprocessing and the dual-mode BELL SpMM kernel. Covers the physics-driven system matrix construction (Sec. IV) and the warp-specialized tensor-core SpMM kernel design (Sec. VI).
- **2_Distributed_ADMM**: Large-scale distributed ADMM-based iterative reconstruction and its evaluation on Tsubame 4.0 H100 GPUs (Sec. V and VII).

## Datasets

See `config/datasets.conf`. Three real-world XCT datasets were acquired using parallel-beam scans at RIKEN SPring-8 and ANL APS-U:

| ID | Projection Shape (Pn x Dc x Dr) | Resolution |
|----|---------------------------------|------------|
| D1 | 3000 x 2448 x 2048              | 2048^2     |
| D2 | 7200 x 4096 x 7488              | 4096^2     |
| D3 | 15001 x 8640 x 14556            | 8192^2     |

## Environment

- Platform: Tsubame 4.0 (HPE Cray XD665, 240 nodes)
- Per-node: 2x AMD EPYC 9654 (96 cores each), 4x NVIDIA H100 SXM5 (94 GB HBM2e, 132 SMs)
- Interconnect: 4x 200 Gbps InfiniBand NDR200 (fat-tree); intra-node 4th-gen NVLink (900 GB/s)
- Software stack: CUDA 12.8.0, OpenMPI 5.0.7 (`--mca coll_tuned_allreduce_algorithm 4`)

## Usage

Clone the repository:

```bash
git clone https://github.com/wudu98/SC26_SparCT_AD.git
cd SC26_SparCT_AD
```
