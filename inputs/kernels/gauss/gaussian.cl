typedef float DATA_TYPE;

#define TILE_SIZE 16
#if defined(TILE2D_COLPAGE)
// 16x16 tiles stored column by column; each tile column is padded to a multiple
// of 4 tiles, so a 4 KiB page (4 tiles) is 4 vertically adjacent tiles of one
// tile column and column bands of any whole number of tiles own whole pages.
#define TILES_PADDED(n) (((((n) / TILE_SIZE) + 3) / 4) * 4)
#define A_INDEX(row, col, n) (((((col) / TILE_SIZE) * TILES_PADDED(n) + ((row) / TILE_SIZE)) * TILE_SIZE * TILE_SIZE) + (((row) % TILE_SIZE) * TILE_SIZE) + ((col) % TILE_SIZE))
#define START(t) ((((t) + 1) / TILE_SIZE) * TILE_SIZE)
#elif defined(TILE2D_LAYOUT)
#define A_INDEX(row, col, n) (((((row) / TILE_SIZE) * ((n) / TILE_SIZE) + ((col) / TILE_SIZE)) * TILE_SIZE * TILE_SIZE) + (((row) % TILE_SIZE) * TILE_SIZE) + ((col) % TILE_SIZE))
#define START(t) ((((t) + 1) / TILE_SIZE) * TILE_SIZE)
#else
#define A_INDEX(row, col, n) ((row) * (n) + (col))
#define START(t) ((t) + 1)
#endif

__kernel void Fan1(
	__global DATA_TYPE* m_dev,
	__global DATA_TYPE* a_dev,
	__global DATA_TYPE* b_dev,
	const int size,
	const int t)
{
	int row = get_global_id(0) + START(t);
	if (row > t && row < size) {
		m_dev[A_INDEX(row, t, size)] = a_dev[A_INDEX(row, t, size)] / a_dev[A_INDEX(t, t, size)];
	}
}

__kernel void Fan2(
	__global DATA_TYPE* m_dev,
	__global DATA_TYPE* a_dev,
	__global DATA_TYPE* b_dev,
	const int size,
	const int t)
{
	int col = get_global_id(0) + START(t);
	int row = get_global_id(1) + START(t);

	if (row > t && col > t && row < size && col < size) {
		DATA_TYPE factor = m_dev[A_INDEX(row, t, size)];
		a_dev[A_INDEX(row, col, size)] -= factor * a_dev[A_INDEX(t, col, size)];

		// Update rhs vector once per row.
		if (col == t + 1) {
			b_dev[row] -= factor * b_dev[t];
		}
	}
}
