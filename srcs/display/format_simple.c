#include "ft_ls.h"

void	display_simple(t_entry *entries, t_options *opts)
{
	t_entry	*cur;

	cur = entries;
	while (cur)
	{
		print_name_colored(cur, opts);
		ft_putchar('\n');
		cur = cur->next;
	}
}
