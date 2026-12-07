/**
 * 3MM kernels used by the detour experiments.
 *
 * E, F, and G are reduction outputs.  Accumulate each output in a private
 * register and write global memory once after its reduction completes.
 * A/C/E are i-major phase operands; B/D/F are j-major local operands under
 * Xdiv. F is written j-major so it remains local in kernel 3.
 */

#if defined(cl_khr_fp64)
#pragma OPENCL EXTENSION cl_khr_fp64 : enable
#elif defined(cl_amd_fp64)
#pragma OPENCL EXTENSION cl_amd_fp64 : enable
#endif

typedef float DATA_TYPE;

__kernel void mm3_kernel1(
    __global DATA_TYPE *A,
    __global DATA_TYPE *B,
    __global DATA_TYPE *E,
    int ni,
    int nj,
    int nk)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < ni) && (j < nj)) {
		DATA_TYPE acc = 0;

		for (int k = 0; k < nk; k++) {
			acc += A[i * nk + k] * B[j * nk + k];
		}

		E[i * nj + j] = acc;
	}
}

__kernel void mm3_kernel2(
    __global DATA_TYPE *C,
    __global DATA_TYPE *D,
    __global DATA_TYPE *F,
    int nj,
    int nl,
    int nm)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < nj) && (j < nl)) {
		DATA_TYPE acc = 0;

		for (int k = 0; k < nm; k++) {
			acc += C[i * nm + k] * D[j * nm + k];
		}

		F[j * nj + i] = acc;
	}
}

__kernel void mm3_kernel3(
    __global DATA_TYPE *E,
    __global DATA_TYPE *F,
    __global DATA_TYPE *G,
    int ni,
    int nl,
    int nj)
{
	int j = get_global_id(0);
	int i = get_global_id(1);

	if ((i < ni) && (j < nl)) {
		DATA_TYPE acc = 0;

		for (int k = 0; k < nj; k++) {
			acc += E[i * nj + k] * F[j * nj + k];
		}

		G[i * nl + j] = acc;
	}
}
