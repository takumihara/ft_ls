#include "ft_ls.h"

t_entry	*create_entry(char *name, char *dir_path)
{
	t_entry	*entry;

	entry = new_entry();
	if (!entry)
		return (NULL);
	entry->name = ft_strdup(name);
	entry->path = join_path(dir_path, name);
	if (!entry->name || !entry->path)
	{
		free_entry(entry);
		return (NULL);
	}
	if (lstat(entry->path, &entry->stat) < 0)
	{
		entry->stat_error = errno;
		g_exit_status = EXIT_MINOR;
	}
	else
	{
		if (S_ISLNK(entry->stat.st_mode))
			get_link_target(entry);
		get_acl_xattr(entry);
	}
	return (entry);
}

static int	should_skip_entry(char *name, t_options *opts)
{
	if (opts->a)
		return (0);
	if (opts->A)
	{
		if (ft_strcmp(name, ".") == 0 || ft_strcmp(name, "..") == 0)
			return (1);
		return (0);
	}
	if (name[0] == '.')
		return (1);
	return (0);
}

t_entry	*read_directory(char *path, t_options *opts)
{
	DIR				*dir;
	struct dirent	*dp;
	t_entry			*entries;
	t_entry			*entry;

	entries = NULL;
	dir = opendir(path);
	if (!dir)
	{
		print_error(path);
		g_exit_status = EXIT_MINOR;
		return (NULL);
	}
	while (1)
	{
		dp = readdir(dir);
		if (!dp)
			break ;
		if (should_skip_entry(dp->d_name, opts))
			continue ;
		entry = create_entry(dp->d_name, path);
		if (entry)
			add_entry(&entries, entry);
	}
	closedir(dir);
	return (entries);
}
