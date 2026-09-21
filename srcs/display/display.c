#include "ft_ls.h"

void	display_dir_header(char *path)
{
	ft_putstr(path);
	ft_putstr(":\n");
}

void	display_total(t_entry *entries)
{
	t_entry		*cur;
	blkcnt_t	total;

	total = 0;
	cur = entries;
	while (cur)
	{
		if (!cur->stat_error)
			total += cur->stat.st_blocks;
		cur = cur->next;
	}
	ft_putstr("total ");
	ft_putnbr((long long)total);
	ft_putchar('\n');
}

void	display_entries(t_entry *entries, t_options *opts)
{
	if (!entries)
		return ;
	if (opts->l || opts->g)
		display_long(entries, opts);
	else if (opts->one || !opts->is_tty)
		display_simple(entries, opts);
	else
		display_columns(entries, opts);
}
