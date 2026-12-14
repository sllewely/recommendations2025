<script lang="ts">
	import Avatar from "$lib/components/users/Avatar.svelte";
	import { Button } from "$lib/components/ui/button/index.js";
	import type { User } from "$lib/api_calls/types";

	let {
		friend,
		onclick,
		buttonAriaLabel,
		buttonLabel,
	}: {
		friend: User;
		onclick: () => void;
		buttonAriaLabel: string;
		buttonLabel: string;
	} = $props();
</script>

<li class="flex items-center gap-2 mb-2">
	<Avatar user={friend} class="h-8 mr-1" />
	<p>{friend.name}</p>
	<Button
		type="button"
		class="border border-dashed border-yellow-600 text-yellow-600 hover:border-solid hover:border-yellow-700 hover:text-yellow-700 dark:border-yellow-400 dark:text-yellow-400 dark:hover:border-yellow-300 dark:hover:text-yellow-300 cursor-pointer px-3 py-1.5 text-sm h-6"
		variant="outline"
		aria-label={buttonAriaLabel}
		{onclick}
		>{buttonLabel}
	</Button>
</li>
