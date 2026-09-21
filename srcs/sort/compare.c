#include "ft_ls.h"

int	cmp_name(t_entry *a, t_entry *b, t_options *opts)
{
	(void)opts;
	return (ft_strcmp(a->name, b->name));
}

int	cmp_time(t_entry *a, t_entry *b, t_options *opts)
{
	time_t	time_a;
	time_t	time_b;
	int		name_cmp;

	if (opts->u)
	{
		time_a = a->stat.st_atime;
		time_b = b->stat.st_atime;
	}
	else
	{
		time_a = a->stat.st_mtime;
		time_b = b->stat.st_mtime;
	}
	if (time_b > time_a)
		return (1);
	if (time_b < time_a)
		return (-1);
	name_cmp = ft_strcmp(a->name, b->name);
	return (name_cmp);
}

int	cmp_size(t_entry *a, t_entry *b, t_options *opts)
{
	int	name_cmp;

	(void)opts;
	if (b->stat.st_size > a->stat.st_size)
		return (1);
	if (b->stat.st_size < a->stat.st_size)
		return (-1);
	name_cmp = ft_strcmp(a->name, b->name);
	return (name_cmp);
}
