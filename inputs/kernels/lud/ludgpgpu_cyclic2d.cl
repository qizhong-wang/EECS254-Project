// Rodinia 3.1 / GPGPU-Sim blocked LUD computation, ported from CUDA to OpenCL.
// The only data change is a packed 16x16-tile index for 4 KiB page placement.
// Source: gpgpu-sim_simulations/benchmarks/src/cuda/rodinia/3.1/cuda/lud/cuda/lud_kernel.cu
#define BLOCK_SIZE 16
#ifdef LUD_ROW_MAJOR
#define A_INDEX(row, col, n) ((row) * (n) + (col))
#else
#define A_INDEX(row, col, n) (((((row) / BLOCK_SIZE) * ((n) / BLOCK_SIZE) + ((col) / BLOCK_SIZE)) * BLOCK_SIZE * BLOCK_SIZE) + (((row) % BLOCK_SIZE) * BLOCK_SIZE) + ((col) % BLOCK_SIZE))
#endif

__kernel void ludgpgpu_diagonal(__global float *A, int k, int n)
{
	const int tx = get_local_id(0);
	__local float tile[BLOCK_SIZE][BLOCK_SIZE];

	for (int row = 0; row < BLOCK_SIZE; row++)
		tile[row][tx] = A[A_INDEX(k + row, k + tx, n)];
	barrier(CLK_LOCAL_MEM_FENCE);

	for (int pivot = 0; pivot < BLOCK_SIZE - 1; pivot++) {
		if (tx > pivot) {
			for (int j = 0; j < pivot; j++)
				tile[tx][pivot] -= tile[tx][j] * tile[j][pivot];
			tile[tx][pivot] /= tile[pivot][pivot];
		}
		barrier(CLK_LOCAL_MEM_FENCE);
		if (tx > pivot) {
			for (int j = 0; j <= pivot; j++)
				tile[pivot + 1][tx] -= tile[pivot + 1][j] * tile[j][tx];
		}
		barrier(CLK_LOCAL_MEM_FENCE);
	}

	// The first row is unchanged in the original Rodinia kernel.
	for (int row = 1; row < BLOCK_SIZE; row++)
		A[A_INDEX(k + row, k + tx, n)] = tile[row][tx];
}

// One 32-thread CTA updates both the top and left perimeter tiles, matching
// the GPGPU-Sim Rodinia launch and its single uniform post-compute barrier.
__kernel void ludgpgpu_perimeter(__global float *A, int k, int n)
{
	const int tx = get_local_id(0);
	const int block = get_group_id(0) + 1;
	__local float diag[BLOCK_SIZE][BLOCK_SIZE];
	__local float top[BLOCK_SIZE][BLOCK_SIZE];
	__local float left[BLOCK_SIZE][BLOCK_SIZE];

	if (tx < BLOCK_SIZE) {
		for (int row = 0; row < BLOCK_SIZE / 2; row++)
			diag[row][tx] = A[A_INDEX(k + row, k + tx, n)];
		for (int row = 0; row < BLOCK_SIZE; row++)
			top[row][tx] = A[A_INDEX(k + row, k + block * BLOCK_SIZE + tx, n)];
	} else {
		const int idx = tx - BLOCK_SIZE;
		for (int row = BLOCK_SIZE / 2; row < BLOCK_SIZE; row++)
			diag[row][idx] = A[A_INDEX(k + row, k + idx, n)];
		for (int row = 0; row < BLOCK_SIZE; row++)
			left[row][idx] = A[A_INDEX(k + block * BLOCK_SIZE + row, k + idx, n)];
	}
	barrier(CLK_LOCAL_MEM_FENCE);

	if (tx < BLOCK_SIZE) {
		for (int row = 1; row < BLOCK_SIZE; row++)
			for (int j = 0; j < row; j++)
				top[row][tx] -= diag[row][j] * top[j][tx];
	} else {
		const int idx = tx - BLOCK_SIZE;
		for (int col = 0; col < BLOCK_SIZE; col++) {
			for (int j = 0; j < col; j++)
				left[idx][col] -= left[idx][j] * diag[j][col];
			left[idx][col] /= diag[col][col];
		}
	}
	barrier(CLK_LOCAL_MEM_FENCE);

	if (tx < BLOCK_SIZE) {
		for (int row = 1; row < BLOCK_SIZE; row++)
			A[A_INDEX(k + row, k + block * BLOCK_SIZE + tx, n)] = top[row][tx];
	} else {
		const int idx = tx - BLOCK_SIZE;
		for (int row = 0; row < BLOCK_SIZE; row++)
			A[A_INDEX(k + block * BLOCK_SIZE + row, k + idx, n)] = left[row][idx];
	}
}

__kernel void ludgpgpu_internal(__global float *A, int k, int n)
{
	const int tx = get_local_id(0);
	const int ty = get_local_id(1);
	const int row = k + (get_group_id(1) + 1) * BLOCK_SIZE + ty;
	const int col = k + (get_group_id(0) + 1) * BLOCK_SIZE + tx;
	__local float top[BLOCK_SIZE][BLOCK_SIZE];
	__local float left[BLOCK_SIZE][BLOCK_SIZE];

	top[ty][tx] = A[A_INDEX(k + ty, col, n)];
	left[ty][tx] = A[A_INDEX(row, k + tx, n)];
	barrier(CLK_LOCAL_MEM_FENCE);

	float sum = 0.0f;
	for (int j = 0; j < BLOCK_SIZE; j++)
		sum += left[ty][j] * top[j][tx];
	A[A_INDEX(row, col, n)] -= sum;
}
