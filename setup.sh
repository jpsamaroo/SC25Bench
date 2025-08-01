#!/bin/bash

curl -fsSL https://install.julialang.org | sh
source ~/.bashrc
julia -e 'using Pkg; Pkg.add("Dagger"); Pkg.add("LinearAlgebra"); Pkg.add("Distributed"); Pkg.add("DistributedNext")'
julia -e 'using Dagger; Dagger.set_distributed_package!("DistributedNext")'
sudo yum install -y htop
echo "Done"
