#include "ft_ls.h"

int	num_digits(long long n)
{
	int	count;

	if (n <= 0)
		return (1);
	count = 0;
	while (n > 0)
	{
		count++;
		n /= 10;
	}
	return (count);
}

int	ft_max(int a, int b)
{
	if (a > b)
		return (a);
	return (b);
}
