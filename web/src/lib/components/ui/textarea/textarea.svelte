<script lang="ts">
	import { cn, type WithElementRef, type WithoutChildren } from "$lib/utils.js";
	import type { HTMLTextareaAttributes } from "svelte/elements";

	let {
		ref = $bindable(null),
		value = $bindable(),
		class: className,
		"data-slot": dataSlot = "textarea",
		...restProps
	}: WithoutChildren<WithElementRef<HTMLTextareaAttributes>> = $props();
</script>

<textarea
	bind:this={ref}
	data-slot={dataSlot}
	class={cn(
		"flex field-sizing-content min-h-20 resize-y",
		"w-full min-w-0 border border-dashed border-zinc-400 bg-zinc-100 px-3 py-1.5 text-sm text-zinc-900 placeholder:text-zinc-400 outline-none dark:border-zinc-500 dark:bg-zinc-700/50 dark:text-zinc-100 dark:placeholder:text-zinc-500 focus:border-solid focus:border-zinc-600 dark:focus:border-zinc-300 disabled:cursor-not-allowed disabled:opacity-60 aria-invalid:border-red-600",
		className,
	)}
	bind:value
	{...restProps}
></textarea>
