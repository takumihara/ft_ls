#include "ft_ls.h"

char	*join_path(char *dir, char *name)
{
	char	*tmp;
	char	*result;
	size_t	dir_len;

	if (!dir || !name)
		return (NULL);
	dir_len = ft_strlen(dir);
	if (dir_len > 0 && dir[dir_len - 1] == '/')
	{
		result = ft_strjoin(dir, name);
	}
	else
	{
		tmp = ft_strjoin(dir, "/");
		if (!tmp)
			return (NULL);
		result = ft_strjoin(tmp, name);
		free(tmp);
	}
	return (result);
}

char	*ft_strdup_safe(const char *s)
{
	if (!s)
		return (NULL);
	return (ft_strdup(s));
}
