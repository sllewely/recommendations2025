<script lang="ts" module>
	import { cn, type WithElementRef } from "$lib/utils.js";
	import type { HTMLAnchorAttributes, HTMLButtonAttributes } from "svelte/elements";
	import { type VariantProps, tv } from "tailwind-variants";

	export const buttonVariants = tv({
		// dashed outline buttons from the redesign (f6826f0, components/Button.svelte)
		base: "inline-flex shrink-0 cursor-pointer items-center justify-center gap-2 border bg-transparent text-sm whitespace-nowrap transition-colors outline-none focus-visible:border-solid aria-invalid:border-red-600 disabled:pointer-events-none disabled:opacity-50 aria-disabled:pointer-events-none aria-disabled:opacity-50 [&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4",
		variants: {
			variant: {
				default:
					"border-dashed border-yellow-600 text-yellow-600 dark:border-yellow-400 dark:text-yellow-400 hover:border-solid hover:border-yellow-700 hover:text-yellow-700 dark:hover:border-yellow-300 dark:hover:text-yellow-300",
				destructive:
					"border-dashed border-red-600 text-red-600 dark:border-red-400 dark:text-red-400 hover:border-solid hover:border-red-700 hover:text-red-700 dark:hover:border-red-300 dark:hover:text-red-300",
				outline:
					"border-dashed border-zinc-500 text-zinc-500 dark:border-zinc-400 dark:text-zinc-400 hover:border-solid hover:border-zinc-600 hover:text-zinc-600 dark:hover:border-zinc-300 dark:hover:text-zinc-300",
				secondary:
					"border-dashed border-zinc-500 text-zinc-500 dark:border-zinc-400 dark:text-zinc-400 hover:border-solid hover:border-zinc-600 hover:text-zinc-600 dark:hover:border-zinc-300 dark:hover:text-zinc-300",
				ghost: "border-transparent hover:bg-zinc-100 dark:hover:bg-zinc-700/50",
				link: "border-transparent text-amber-500 dark:text-amber-400 underline-offset-4 hover:underline",
				event:
					"border-dashed border-yellow-600 text-yellow-600 dark:border-yellow-400 dark:text-yellow-400 hover:border-solid hover:border-yellow-700 hover:text-yellow-700 dark:hover:border-yellow-300 dark:hover:text-yellow-300",
				post: "border-dashed border-yellow-600 text-yellow-600 dark:border-yellow-400 dark:text-yellow-400 hover:border-solid hover:border-yellow-700 hover:text-yellow-700 dark:hover:border-yellow-300 dark:hover:text-yellow-300",
				recommendation:
					"border-dashed border-yellow-600 text-yellow-600 dark:border-yellow-400 dark:text-yellow-400 hover:border-solid hover:border-yellow-700 hover:text-yellow-700 dark:hover:border-yellow-300 dark:hover:text-yellow-300",
				rsvp_going: "rounded-full border-transparent bg-lime-200 text-black hover:bg-lime-300",
				rsvp_interested:
					"rounded-full border-transparent bg-amber-200 text-black hover:bg-amber-300",
				rsvp_invited:
					"rounded-full border-transparent bg-yellow-200 text-black hover:bg-yellow-300",
				rsvp_hide: "rounded-full border-transparent bg-zinc-200 text-black hover:bg-zinc-300",
			},
			size: {
				default: "h-8 px-3 py-1.5",
				sm: "h-7 gap-1.5 px-2.5",
				lg: "h-9 px-4",
				icon: "size-8",
				"icon-sm": "size-7",
				"icon-lg": "size-9",
			},
		},
		defaultVariants: {
			variant: "default",
			size: "default",
		},
	});

	export type ButtonVariant = VariantProps<typeof buttonVariants>["variant"];
	export type ButtonSize = VariantProps<typeof buttonVariants>["size"];

	export type ButtonProps = WithElementRef<HTMLButtonAttributes> &
		WithElementRef<HTMLAnchorAttributes> & {
			variant?: ButtonVariant;
			size?: ButtonSize;
		};
</script>

<script lang="ts">
	let {
		class: className,
		variant = "default",
		size = "default",
		ref = $bindable(null),
		href = undefined,
		type = "button",
		disabled,
		children,
		...restProps
	}: ButtonProps = $props();
</script>

{#if href}
	<a
		bind:this={ref}
		data-slot="button"
		class={cn(buttonVariants({ variant, size }), className)}
		href={disabled ? undefined : href}
		aria-disabled={disabled}
		role={disabled ? "link" : undefined}
		tabindex={disabled ? -1 : undefined}
		{...restProps}
	>
		{@render children?.()}
	</a>
{:else}
	<button
		bind:this={ref}
		data-slot="button"
		class={cn(buttonVariants({ variant, size }), className)}
		{type}
		{disabled}
		{...restProps}
	>
		{@render children?.()}
	</button>
{/if}
