#include "ft_ls.h"

void	ft_putchar(char c)
{
	write(STDOUT_FILENO, &c, 1);
}

void	ft_putstr(char *s)
{
	if (s)
		write(STDOUT_FILENO, s, ft_strlen(s));
}

void	ft_putnbr(long long n)
{
	if (n < 0)
	{
		ft_putchar('-');
		n = -n;
	}
	if (n >= 10)
		ft_putnbr(n / 10);
	ft_putchar('0' + (n % 10));
}

void	ft_putstr_padded(char *s, int width, int left_align)
{
	int	len;
	int	padding;

	len = ft_strlen(s);
	padding = width - len;
	if (padding < 0)
		padding = 0;
	if (!left_align)
	{
		while (padding-- > 0)
			ft_putchar(' ');
	}
	ft_putstr(s);
	if (left_align)
	{
		while (padding-- > 0)
			ft_putchar(' ');
	}
}

void	ft_putnbr_padded(long long n, int width)
{
	int			digits;
	int			padding;
	long long	tmp;

	digits = 0;
	tmp = n;
	if (n <= 0)
		digits = 1;
	while (tmp > 0)
	{
		digits++;
		tmp /= 10;
	}
	padding = width - digits;
	while (padding-- > 0)
		ft_putchar(' ');
	ft_putnbr(n);
}
