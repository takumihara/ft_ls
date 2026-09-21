#include "ft_ls.h"

static int	get_max_name_len(t_entry *entries)
{
	t_entry	*cur;
	int		max_len;
	int		len;

	max_len = 0;
	cur = entries;
	while (cur)
	{
		len = ft_strlen(cur->name);
		if (len > max_len)
			max_len = len;
		cur = cur->next;
	}
	return (max_len);
}

static t_entry	**entries_to_array(t_entry *entries, int count)
{
	t_entry	**arr;
	t_entry	*cur;
	int		i;

	arr = malloc(sizeof(t_entry *) * count);
	if (!arr)
		return (NULL);
	cur = entries;
	i = 0;
	while (cur && i < count)
	{
		arr[i] = cur;
		cur = cur->next;
		i++;
	}
	return (arr);
}

static void	print_columns(t_entry **arr, int count, int cols, int rows,
		int col_width, t_options *opts)
{
	int		row;
	int		col;
	int		idx;
	int		len;

	row = 0;
	while (row < rows)
	{
		col = 0;
		while (col < cols)
		{
			idx = col * rows + row;
			if (idx < count)
			{
				print_name_colored(arr[idx], opts);
				if (col < cols - 1 && (col + 1) * rows + row < count)
				{
					len = ft_strlen(arr[idx]->name);
					while (len++ < col_width)
						ft_putchar(' ');
				}
			}
			col++;
		}
		ft_putchar('\n');
		row++;
	}
}

void	display_columns(t_entry *entries, t_options *opts)
{
	int		count;
	int		max_len;
	int		col_width;
	int		cols;
	int		rows;
	t_entry	**arr;

	count = count_entries(entries);
	if (count == 0)
		return ;
	max_len = get_max_name_len(entries);
	col_width = max_len + 2;
	if (col_width > opts->term_width)
		col_width = opts->term_width;
	cols = opts->term_width / col_width;
	if (cols == 0)
		cols = 1;
	rows = (count + cols - 1) / cols;
	arr = entries_to_array(entries, count);
	if (!arr)
	{
		display_simple(entries, opts);
		return ;
	}
	print_columns(arr, count, cols, rows, col_width, opts);
	free(arr);
}
