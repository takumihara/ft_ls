#include "ft_ls.h"

void	init_options(t_options *opts)
{
	opts->l = 0;
	opts->R = 0;
	opts->a = 0;
	opts->r = 0;
	opts->t = 0;
	opts->u = 0;
	opts->f = 0;
	opts->g = 0;
	opts->d = 0;
	opts->G = 0;
	opts->one = 0;
	opts->S = 0;
	opts->A = 0;
	opts->show_total = 0;
	opts->show_dir_name = 0;
	opts->is_tty = isatty(STDOUT_FILENO);
	opts->term_width = 80;
	if (opts->is_tty)
	{
		struct winsize	ws;
		if (ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws) == 0 && ws.ws_col > 0)
			opts->term_width = ws.ws_col;
	}
}

static int	set_option(char c, t_options *opts)
{
	if (c == 'l')
		opts->l = 1;
	else if (c == 'R')
		opts->R = 1;
	else if (c == 'a')
		opts->a = 1;
	else if (c == 'r')
		opts->r = 1;
	else if (c == 't')
		opts->t = 1;
	else if (c == 'u')
		opts->u = 1;
	else if (c == 'f')
	{
		opts->f = 1;
		opts->a = 1;
	}
	else if (c == 'g')
	{
		opts->g = 1;
		opts->l = 1;
	}
	else if (c == 'd')
		opts->d = 1;
	else if (c == 'G')
		opts->G = 1;
	else if (c == '1')
		opts->one = 1;
	else if (c == 'S')
		opts->S = 1;
	else if (c == 'A')
		opts->A = 1;
	else
		return (0);
	return (1);
}

static int	parse_option_string(char *str, t_options *opts)
{
	int	i;

	i = 1;
	while (str[i])
	{
		if (!set_option(str[i], opts))
		{
			print_illegal_option(str[i]);
			return (-1);
		}
		i++;
	}
	return (0);
}

int	parse_options(int argc, char **argv, t_options *opts)
{
	int	i;

	i = 1;
	while (i < argc)
	{
		if (argv[i][0] != '-' || argv[i][1] == '\0')
			break ;
		if (argv[i][0] == '-' && argv[i][1] == '-' && argv[i][2] == '\0')
		{
			i++;
			break ;
		}
		if (parse_option_string(argv[i], opts) < 0)
			return (-1);
		i++;
	}
	return (i);
}
