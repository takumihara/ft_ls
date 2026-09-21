#include "ft_ls.h"

void	format_time(time_t file_time, char *buf)
{
	char	*ctime_str;
	time_t	now;
	time_t	six_months;
	int		i;

	now = time(NULL);
	six_months = SIX_MONTHS;
	ctime_str = ctime(&file_time);
	if (!ctime_str)
	{
		ft_memcpy(buf, "            ", 12);
		buf[12] = '\0';
		return ;
	}
	i = 0;
	while (i < 3)
	{
		buf[i] = ctime_str[4 + i];
		i++;
	}
	buf[3] = ' ';
	buf[4] = ctime_str[8];
	buf[5] = ctime_str[9];
	buf[6] = ' ';
	if (file_time < now - six_months || file_time > now + six_months)
	{
		buf[7] = ' ';
		buf[8] = ctime_str[20];
		buf[9] = ctime_str[21];
		buf[10] = ctime_str[22];
		buf[11] = ctime_str[23];
	}
	else
	{
		buf[7] = ctime_str[11];
		buf[8] = ctime_str[12];
		buf[9] = ctime_str[13];
		buf[10] = ctime_str[14];
		buf[11] = ctime_str[15];
	}
	buf[12] = '\0';
}
