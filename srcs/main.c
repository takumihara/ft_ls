#include "ft_ls.h"

int	g_exit_status = EXIT_SUCCESS;

int	main(int argc, char **argv)
{
	t_options	opts;
	t_entry		*targets;
	int			opt_end;

	init_options(&opts);
	opt_end = parse_options(argc, argv, &opts);
	if (opt_end < 0)
		return (EXIT_MAJOR);
	targets = parse_targets(argc, argv, opt_end, &opts);
	process_targets(targets, &opts);
	return (g_exit_status);
}
