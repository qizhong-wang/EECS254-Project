/**
 * 2MM kernels used by the detour experiments.
 *
 * Each reduction is accumulated in a private register.  tmp and D are each
 * committed once per output element instead of once per k iteration.
 * A/tmp use i-major layout to form long WG-row phases. B/C use j-major
 * layout so Xdiv makes the right-hand operand local without a k-owner cycle.
 */

#if defined(cl_khr_fp64)
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
#elif defined(cl_amd_fp64)
#pragma OPENCL EXTENSION cl_amd_fp64 : enable
#endif

typedef float DATA_TYPE;

__kernel void mm2_kernel1(
    __global DATA_TYPE *tmp,
    __global DATA_TYPE *A,
    __global DATA_TYPE *B,
    int ni,
    int nj,
    int nk,
    int nl,
    DATA_TYPE alpha,
    DATA_TYPE beta)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < ni) && (j < nj)) {
		DATA_TYPE acc = 0;

		for (int k = 0; k < nk; k++) {
			acc += alpha * A[i * nk + k] * B[j * nk + k];
		}

		tmp[i * nj + j] = acc;
	}
}

__kernel void mm2_kernel2(
    __global DATA_TYPE *tmp,
    __global DATA_TYPE *C,
    __global DATA_TYPE *D,
    int ni,
    int nj,
    int nk,
    int nl,
    DATA_TYPE alpha,
    DATA_TYPE beta)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < ni) && (j < nl)) {
		int d_index = i * nl + j;
		DATA_TYPE acc = beta * D[d_index];

		for (int k = 0; k < nj; k++) {
			acc += tmp[i * nj + k] * C[j * nj + k];
		}

		D[d_index] = acc;
	}
}
