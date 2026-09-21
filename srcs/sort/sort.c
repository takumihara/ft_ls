#include "ft_ls.h"

static t_entry	*get_middle(t_entry *head)
{
	t_entry	*slow;
	t_entry	*fast;

	if (!head)
		return (head);
	slow = head;
	fast = head->next;
	while (fast && fast->next)
	{
		slow = slow->next;
		fast = fast->next->next;
	}
	return (slow);
}

static t_entry	*merge(t_entry *left, t_entry *right,
		int (*cmp)(t_entry *, t_entry *, t_options *), t_options *opts)
{
	t_entry	dummy;
	t_entry	*tail;

	tail = &dummy;
	dummy.next = NULL;
	while (left && right)
	{
		if (cmp(left, right, opts) <= 0)
		{
			tail->next = left;
			left = left->next;
		}
		else
		{
			tail->next = right;
			right = right->next;
		}
		tail = tail->next;
	}
	if (left)
		tail->next = left;
	else
		tail->next = right;
	return (dummy.next);
}

t_entry	*merge_sort(t_entry *list,
		int (*cmp)(t_entry *, t_entry *, t_options *), t_options *opts)
{
	t_entry	*middle;
	t_entry	*right;
	t_entry	*left;

	if (!list || !list->next)
		return (list);
	middle = get_middle(list);
	right = middle->next;
	middle->next = NULL;
	left = merge_sort(list, cmp, opts);
	right = merge_sort(right, cmp, opts);
	return (merge(left, right, cmp, opts));
}

static t_entry	*reverse_list(t_entry *list)
{
	t_entry	*prev;
	t_entry	*current;
	t_entry	*next;

	prev = NULL;
	current = list;
	while (current)
	{
		next = current->next;
		current->next = prev;
		prev = current;
		current = next;
	}
	return (prev);
}

void	sort_entries(t_entry **entries, t_options *opts)
{
	int		(*cmp)(t_entry *, t_entry *, t_options *);

	if (!entries || !*entries || opts->f)
		return ;
	if (opts->S)
		cmp = cmp_size;
	else if (opts->t)
		cmp = cmp_time;
	else
		cmp = cmp_name;
	*entries = merge_sort(*entries, cmp, opts);
	if (opts->r)
		*entries = reverse_list(*entries);
}
