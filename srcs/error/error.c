#include "ft_ls.h"

static void	ft_putstr_fd(char *s, int fd)
{
	if (s)
		write(fd, s, ft_strlen(s));
}

static void	ft_putchar_fd(char c, int fd)
{
	write(fd, &c, 1);
}

void	print_error(char *target)
{
	ft_putstr_fd("ft_ls: ", STDERR_FILENO);
	ft_putstr_fd(target, STDERR_FILENO);
	ft_putstr_fd(": ", STDERR_FILENO);
	ft_putstr_fd(strerror(errno), STDERR_FILENO);
	ft_putchar_fd('\n', STDERR_FILENO);
	g_exit_status = EXIT_MINOR;
}

void	print_illegal_option(char c)
{
	ft_putstr_fd("ft_ls: illegal option -- ", STDERR_FILENO);
	ft_putchar_fd(c, STDERR_FILENO);
	ft_putchar_fd('\n', STDERR_FILENO);
	print_usage();
}

void	print_usage(void)
{
	ft_putstr_fd("usage: ft_ls [-lRartugfdGSA1] [file ...]\n", STDERR_FILENO);
}
