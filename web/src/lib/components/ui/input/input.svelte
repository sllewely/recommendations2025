<script lang="ts">
	import type { HTMLInputAttributes, HTMLInputTypeAttribute } from "svelte/elements";
	import { cn, type WithElementRef } from "$lib/utils.js";

	type InputType = Exclude<HTMLInputTypeAttribute, "file">;

	type Props = WithElementRef<
		Omit<HTMLInputAttributes, "type"> &
			({ type: "file"; files?: FileList } | { type?: InputType; files?: undefined })
	>;

	let {
		ref = $bindable(null),
		value = $bindable(),
		type,
		files = $bindable(),
		class: className,
		"data-slot": dataSlot = "input",
		...restProps
	}: Props = $props();
</script>

{#if type === "file"}
	<input
		bind:this={ref}
		data-slot={dataSlot}
		class={cn(
			"flex h-9",
			"w-full min-w-0 border border-dashed border-zinc-400 bg-zinc-100 px-3 py-1.5 text-sm text-zinc-900 placeholder:text-zinc-400 outline-none dark:border-zinc-500 dark:bg-zinc-700/50 dark:text-zinc-100 dark:placeholder:text-zinc-500 focus:border-solid focus:border-zinc-600 dark:focus:border-zinc-300 disabled:cursor-not-allowed disabled:opacity-60 aria-invalid:border-red-600",
			className,
		)}
		type="file"
		bind:files
		bind:value
		{...restProps}
	/>
{:else}
	<input
		bind:this={ref}
		data-slot={dataSlot}
		class={cn(
			"flex h-8",
			"w-full min-w-0 border border-dashed border-zinc-400 bg-zinc-100 px-3 py-1.5 text-sm text-zinc-900 placeholder:text-zinc-400 outline-none dark:border-zinc-500 dark:bg-zinc-700/50 dark:text-zinc-100 dark:placeholder:text-zinc-500 focus:border-solid focus:border-zinc-600 dark:focus:border-zinc-300 disabled:cursor-not-allowed disabled:opacity-60 aria-invalid:border-red-600",
			className,
		)}
		{type}
		bind:value
		{...restProps}
	/>
{/if}
