#include "ft_ls.h"

static int	is_dot_dir(char *name)
{
	if (ft_strcmp(name, ".") == 0)
		return (1);
	if (ft_strcmp(name, "..") == 0)
		return (1);
	return (0);
}

static t_entry	*get_subdirs(t_entry *entries)
{
	t_entry	*dirs;
	t_entry	*cur;
	t_entry	*new_ent;

	dirs = NULL;
	cur = entries;
	while (cur)
	{
		if (!cur->stat_error && S_ISDIR(cur->stat.st_mode)
			&& !is_dot_dir(cur->name))
		{
			new_ent = new_entry();
			if (new_ent)
			{
				new_ent->name = ft_strdup(cur->name);
				new_ent->path = ft_strdup(cur->path);
				if (new_ent->name && new_ent->path)
					add_entry(&dirs, new_ent);
				else
					free_entry(new_ent);
			}
		}
		cur = cur->next;
	}
	return (dirs);
}

int	recurse_directories(t_entry *entries, char *base_path, t_options *opts)
{
	t_entry	*dirs;
	t_entry	*cur;
	t_entry	*subentries;

	(void)base_path;
	dirs = get_subdirs(entries);
	cur = dirs;
	while (cur)
	{
		ft_putchar('\n');
		display_dir_header(cur->path);
		subentries = read_directory(cur->path, opts);
		sort_entries(&subentries, opts);
		if (opts->l || opts->g)
			display_total(subentries);
		display_entries(subentries, opts);
		if (opts->R)
			recurse_directories(subentries, cur->path, opts);
		free_entries(subentries);
		cur = cur->next;
	}
	free_entries(dirs);
	return (0);
}
