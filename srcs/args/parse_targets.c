#include "ft_ls.h"

static void	check_link_to_dir(t_entry *entry)
{
	struct stat	target_stat;

	entry->is_link_to_dir = 0;
	if (S_ISLNK(entry->stat.st_mode))
	{
		if (stat(entry->path, &target_stat) == 0)
		{
			if (S_ISDIR(target_stat.st_mode))
				entry->is_link_to_dir = 1;
		}
	}
}

t_entry	*create_target_entry(char *name)
{
	t_entry	*entry;

	entry = new_entry();
	if (!entry)
		return (NULL);
	entry->name = ft_strdup(name);
	entry->path = ft_strdup(name);
	if (!entry->name || !entry->path)
	{
		free_entry(entry);
		return (NULL);
	}
	if (lstat(name, &entry->stat) < 0)
	{
		entry->stat_error = errno;
		g_exit_status = EXIT_MINOR;
	}
	else
	{
		if (S_ISLNK(entry->stat.st_mode))
			get_link_target(entry);
		check_link_to_dir(entry);
		get_acl_xattr(entry);
	}
	return (entry);
}

t_entry	*parse_targets(int argc, char **argv, int opt_end, t_options *opts)
{
	t_entry	*targets;
	t_entry	*entry;
	int		i;

	targets = NULL;
	if (opt_end >= argc)
	{
		entry = create_target_entry(".");
		if (entry)
			add_entry(&targets, entry);
		return (targets);
	}
	i = opt_end;
	while (i < argc)
	{
		entry = create_target_entry(argv[i]);
		if (entry)
			add_entry_sorted(&targets, entry, cmp_name, opts);
		i++;
	}
	if (count_entries(targets) > 1 || (argc - opt_end) > 1)
		opts->show_dir_name = 1;
	return (targets);
}
