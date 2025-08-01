hosts = ["todo-ec2-worker-1", "todo-ec2-worker-2"]

using DistributedNext

nthread = 16
ws = addprocs(hosts; exeflags="--threads=$nthread",
              exename="julia", dir="/home/ec2-user")

@everywhere println(myid())

@everywhere for w in workers()
    w == myid() && continue
    remotecall_fetch(myid, w)
end

@everywhere using Dagger

@sync for w in ws
    Dagger.@spawn scope=Dagger.scope(worker=w) ()->println(myid())
end

@everywhere using LinearAlgebra
@everywhere println(BLAS.get_num_threads())
@everywhere Dagger.MemPool.MEM_RESERVED[] = 0

N = 10000
nb = 2500

# Cholesky

for i in 1:4
    begin
        @everywhere BLAS.set_num_threads(1)
        assignment = :cycliccol
        a = rand(N, N);
        a = a * a';
        a[diagind(a)] .+= 1;
        Dagger.with_options(;scope=Dagger.scope(;workers=ws)) do
            A = DArray(a, Blocks(nb, nb), assignment);
            @time wait.(A.chunks);
            @time cholesky!(A);
        end
        a = nothing
        nothing
    end
end

for i in 1:4
    begin
        @everywhere [2] begin
            BLAS.set_num_threads($nthread)
            a = rand($N, $N);
            a = a * a';
            a[diagind(a)] .+= 1;
            println("OpenBLAS:")
            @time cholesky!(a);
            nothing
        end
    end
end