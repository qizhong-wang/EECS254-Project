/**
 * GEMM kernel used by the detour experiments.
 *
 * Keep the reduction result in a private register and commit C once.  The
 * original PolyBench/GPU source updated global C in every k iteration, which
 * generated an artificial stream of C writes in the timing simulator.
 */

#if defined(cl_khr_fp64)
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
#elif defined(cl_amd_fp64)
#pragma OPENCL EXTENSION cl_amd_fp64 : enable
#endif

typedef float DATA_TYPE;

__kernel void gemm(
    __global DATA_TYPE *a,
    __global DATA_TYPE *b,
    __global DATA_TYPE *c,
    DATA_TYPE alpha,
    DATA_TYPE beta,
    int ni,
    int nj,
    int nk)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < ni) && (j < nj)) {
		int c_index = i * nj + j;
		DATA_TYPE acc = beta * c[c_index];

		for (int k = 0; k < nk; k++) {
			acc += alpha * a[i * nk + k] * b[k * nj + j];
		}

		c[c_index] = acc;
	}
}
