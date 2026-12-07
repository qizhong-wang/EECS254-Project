typedef float DATA_TYPE;

#define BLOCK_SIZE 16

#ifdef TILE2D_LAYOUT
#define A_INDEX(row, col, n) (((((row) / BLOCK_SIZE) * ((n) / BLOCK_SIZE) + ((col) / BLOCK_SIZE)) * BLOCK_SIZE * BLOCK_SIZE) + (((row) % BLOCK_SIZE) * BLOCK_SIZE) + ((col) % BLOCK_SIZE))
#else
#define A_INDEX(row, col, n) ((row) * (n) + (col))
#endif

__kernel void ludblocked_diagonal(__global DATA_TYPE *A, int k, int n)
{
	int tx = get_local_id(0);
	int ty = get_local_id(1);
	int row = k + ty;
	int col = k + tx;

	__local DATA_TYPE tile[BLOCK_SIZE][BLOCK_SIZE];

	tile[ty][tx] = (row < n && col < n) ? A[A_INDEX(row, col, n)] : 0.0f;
	barrier(CLK_LOCAL_MEM_FENCE);

	for (int pivot = 0; pivot < BLOCK_SIZE; pivot++) {
		if (k + pivot >= n) {
			break;
		}

		if (ty > pivot && tx == pivot && row < n) {
			tile[ty][tx] = tile[ty][tx] / tile[pivot][pivot];
		}
		barrier(CLK_LOCAL_MEM_FENCE);

		if (ty > pivot && tx > pivot && row < n && col < n) {
			tile[ty][tx] -= tile[ty][pivot] * tile[pivot][tx];
		}
		barrier(CLK_LOCAL_MEM_FENCE);
	}

	if (row < n && col < n) {
		A[A_INDEX(row, col, n)] = tile[ty][tx];
	}
}

__kernel void ludblocked_perimeter(__global DATA_TYPE *A, int k, int n)
{
	int tx = get_local_id(0);
	int ty = get_local_id(1);
	int group = get_group_id(0);
	int remaining = n - k - BLOCK_SIZE;
	int side_blocks = (remaining + BLOCK_SIZE - 1) / BLOCK_SIZE;
	int is_top = group < side_blocks;
	int block = is_top ? group : group - side_blocks;
	int block_base = k + BLOCK_SIZE + block * BLOCK_SIZE;

	__local DATA_TYPE diag[BLOCK_SIZE][BLOCK_SIZE];
	__local DATA_TYPE peri[BLOCK_SIZE][BLOCK_SIZE];

	diag[ty][tx] = (k + ty < n && k + tx < n) ?
		A[A_INDEX(k + ty, k + tx, n)] : 0.0f;
	if (is_top) {
		int row = k + ty;
		int col = block_base + tx;
		peri[ty][tx] = (row < n && col < n) ? A[A_INDEX(row, col, n)] : 0.0f;
	} else {
		int row = block_base + ty;
		int col = k + tx;
		peri[ty][tx] = (row < n && col < n) ? A[A_INDEX(row, col, n)] : 0.0f;
	}
	barrier(CLK_LOCAL_MEM_FENCE);

	if (is_top) {
		int row = k + ty;
		int col = block_base + tx;
		for (int pivot = 0; pivot < BLOCK_SIZE; pivot++) {
			if (k + pivot >= n) {
				break;
			}
			if (ty > pivot && row < n && col < n) {
				peri[ty][tx] -= diag[ty][pivot] * peri[pivot][tx];
			}
			barrier(CLK_LOCAL_MEM_FENCE);
		}
		if (row < n && col < n) {
			A[A_INDEX(row, col, n)] = peri[ty][tx];
		}
	} else {
		int row = block_base + ty;
		int col = k + tx;
		for (int pivot = 0; pivot < BLOCK_SIZE; pivot++) {
			if (k + pivot >= n) {
				break;
			}
			if (tx == pivot && row < n && col < n) {
				peri[ty][tx] = peri[ty][tx] / diag[pivot][pivot];
			}
			barrier(CLK_LOCAL_MEM_FENCE);
			if (tx > pivot && row < n && col < n) {
				peri[ty][tx] -= peri[ty][pivot] * diag[pivot][tx];
			}
			barrier(CLK_LOCAL_MEM_FENCE);
		}
		if (row < n && col < n) {
			A[A_INDEX(row, col, n)] = peri[ty][tx];
		}
	}
}

__kernel void ludblocked_internal(__global DATA_TYPE *A, int k, int n)
{
	int tx = get_local_id(0);
	int ty = get_local_id(1);
	int block_col = get_group_id(0);
	int block_row = get_group_id(1);
	int row = k + BLOCK_SIZE + block_row * BLOCK_SIZE + ty;
	int col = k + BLOCK_SIZE + block_col * BLOCK_SIZE + tx;

	__local DATA_TYPE left[BLOCK_SIZE][BLOCK_SIZE];
	__local DATA_TYPE top[BLOCK_SIZE][BLOCK_SIZE];

	left[ty][tx] = (row < n && k + tx < n) ?
		A[A_INDEX(row, k + tx, n)] : 0.0f;
	top[ty][tx] = (k + ty < n && col < n) ?
		A[A_INDEX(k + ty, col, n)] : 0.0f;
	barrier(CLK_LOCAL_MEM_FENCE);

	if (row < n && col < n) {
		DATA_TYPE sum = 0.0f;
		for (int pivot = 0; pivot < BLOCK_SIZE && k + pivot < n; pivot++) {
			sum += left[ty][pivot] * top[pivot][tx];
		}

		A[A_INDEX(row, col, n)] -= sum;
	}
}
