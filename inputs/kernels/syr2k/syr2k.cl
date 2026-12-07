/**
 * SYR2K kernel used by the detour experiments.
 *
 * Keep the reduction result in a private register and commit C once.  The
 * original PolyBench/GPU source updated global C in every k iteration, which
 * generated an artificial stream of remote C writes in the timing simulator.
 */

#if defined(cl_khr_fp64)  // Khronos extension available?
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
#elif defined(cl_amd_fp64)  // AMD extension available?
#pragma OPENCL EXTENSION cl_amd_fp64 : enable
#endif

typedef float DATA_TYPE;


__kernel void syr2k_kernel(
    __global DATA_TYPE *a,
    __global DATA_TYPE *b,
    __global DATA_TYPE *c,
    DATA_TYPE alpha,
    DATA_TYPE beta,
    int ni,
    int nj)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < nj) && (j < nj)) {
		int c_index = i * nj + j;
		DATA_TYPE acc = beta * c[c_index];

		for (int k = 0; k < ni; k++) {
			acc += alpha * a[i * ni + k] * b[j * ni + k]
			     + alpha * b[i * ni + k] * a[j * ni + k];
		}

		c[c_index] = acc;
	}
}
