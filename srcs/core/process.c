#include "ft_ls.h"

static void	separate_targets(t_entry *targets, t_entry **errors,
				t_entry **files, t_entry **dirs)
{
	t_entry	*cur;
	t_entry	*next;

	*errors = NULL;
	*files = NULL;
	*dirs = NULL;
	cur = targets;
	while (cur)
	{
		next = cur->next;
		cur->next = NULL;
		if (cur->stat_error)
			add_entry(errors, cur);
		else if (S_ISDIR(cur->stat.st_mode) || cur->is_link_to_dir)
			add_entry(dirs, cur);
		else
			add_entry(files, cur);
		cur = next;
	}
}

static void	print_errors(t_entry *errors)
{
	t_entry	*cur;

	cur = errors;
	while (cur)
	{
		print_error(cur->name);
		cur = cur->next;
	}
}

int	process_files(t_entry *files, t_options *opts)
{
	if (!files)
		return (0);
	display_entries(files, opts);
	return (1);
}

int	process_dirs(t_entry *dirs, t_options *opts, int print_name)
{
	t_entry	*cur;
	t_entry	*entries;
	int		first;

	first = 1;
	cur = dirs;
	while (cur)
	{
		if (!first || print_name)
		{
			if (!first)
				ft_putchar('\n');
			if (opts->show_dir_name)
				display_dir_header(cur->path);
		}
		entries = read_directory(cur->path, opts);
		sort_entries(&entries, opts);
		if (opts->l || opts->g)
			display_total(entries);
		display_entries(entries, opts);
		if (opts->R)
			recurse_directories(entries, cur->path, opts);
		free_entries(entries);
		first = 0;
		cur = cur->next;
	}
	return (0);
}

static int	process_single_dir(t_entry *dir, t_options *opts)
{
	t_entry	*entries;

	entries = read_directory(dir->path, opts);
	sort_entries(&entries, opts);
	if (opts->l || opts->g)
		display_total(entries);
	display_entries(entries, opts);
	if (opts->R)
		recurse_directories(entries, dir->path, opts);
	free_entries(entries);
	return (0);
}

int	process_targets(t_entry *targets, t_options *opts)
{
	t_entry	*errors;
	t_entry	*files;
	t_entry	*dirs;
	int		had_files;

	if (!targets)
		return (0);
	if (opts->d)
	{
		display_entries(targets, opts);
		return (0);
	}
	separate_targets(targets, &errors, &files, &dirs);
	print_errors(errors);
	free_entries(errors);
	had_files = process_files(files, opts);
	free_entries(files);
	if (had_files && dirs)
		ft_putchar('\n');
	if (dirs && !dirs->next && !had_files && !opts->show_dir_name)
		process_single_dir(dirs, opts);
	else
		process_dirs(dirs, opts, had_files || opts->show_dir_name);
	free_entries(dirs);
	return (0);
}
