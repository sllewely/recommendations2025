<script lang="ts">
	import type { HTMLAttributes } from "svelte/elements";
	import { cn } from "$lib/utils.js";

	type $$Props = HTMLAttributes<HTMLDivElement>;

	let className: $$Props["class"] = undefined;
	export { className as class };
</script>

<div
	class={cn(
		"rounded-xl bg-zinc-100 text-zinc-900 dark:bg-zinc-700/50 dark:text-zinc-100",
		className,
	)}
	{...$$restProps}
>
	<slot />
</div>
