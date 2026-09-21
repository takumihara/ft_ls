#include "ft_ls.h"

static char	*get_special_color(t_entry *entry)
{
	mode_t	mode;

	mode = entry->stat.st_mode;
	if (S_ISDIR(mode))
	{
		if (mode & S_ISVTX && mode & S_IWOTH)
			return (COLOR_STICKY_OW);
		if (mode & S_IWOTH)
			return (COLOR_STICKY_OW);
		if (mode & S_ISVTX)
			return (COLOR_STICKY);
	}
	if (S_ISREG(mode))
	{
		if (mode & S_ISUID)
			return (COLOR_SETUID);
		if (mode & S_ISGID)
			return (COLOR_SETGID);
	}
	return (NULL);
}

char	*get_color(t_entry *entry)
{
	mode_t	mode;
	char	*special;

	if (entry->stat_error)
		return (NULL);
	mode = entry->stat.st_mode;
	special = get_special_color(entry);
	if (special)
		return (special);
	if (S_ISDIR(mode))
		return (COLOR_DIR);
	if (S_ISLNK(mode))
		return (COLOR_LINK);
	if (S_ISBLK(mode))
		return (COLOR_BLOCK);
	if (S_ISCHR(mode))
		return (COLOR_CHAR);
	if (S_ISSOCK(mode))
		return (COLOR_SOCK);
	if (S_ISFIFO(mode))
		return (COLOR_FIFO);
	if (S_ISREG(mode) && (mode & (S_IXUSR | S_IXGRP | S_IXOTH)))
		return (COLOR_EXEC);
	return (NULL);
}

void	print_name_colored(t_entry *entry, t_options *opts)
{
	char	*color;

	if (opts->G && opts->is_tty)
	{
		color = get_color(entry);
		if (color)
		{
			ft_putstr(color);
			ft_putstr(entry->name);
			ft_putstr(COLOR_RESET);
			return ;
		}
	}
	ft_putstr(entry->name);
}
