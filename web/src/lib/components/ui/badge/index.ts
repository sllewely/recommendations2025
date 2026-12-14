import { type VariantProps, tv } from "tailwind-variants";

export { default as Badge } from "./badge.svelte";
export { default as RsvpBadge } from "./RsvpBadge.svelte";
export { default as FriendshipBadge } from "./FriendshipBadge.svelte";

export const badgeVariants = tv({
	base: "inline-flex select-none items-center rounded-md border border-transparent px-2 py-0.5 text-xs font-semibold transition-colors focus:outline-none",
	variants: {
		variant: {
			default: "bg-amber-500/10 text-amber-600 dark:bg-amber-400/10 dark:text-amber-400",
			secondary: "bg-zinc-400/10 text-zinc-500 dark:text-zinc-400",
			destructive: "bg-red-500/10 text-red-600 dark:bg-red-400/10 dark:text-red-400",
			outline:
				"border-dashed border-zinc-500 text-zinc-600 dark:border-zinc-400 dark:text-zinc-300",
			going: "bg-lime-500/10 text-lime-600 dark:bg-lime-400/10 dark:text-lime-400",
			invited: "bg-orange-500/10 text-orange-600 dark:bg-orange-400/10 dark:text-orange-400",
			interested: "bg-amber-500/10 text-amber-600 dark:bg-amber-400/10 dark:text-amber-400",
			not_going: "bg-zinc-400/10 text-zinc-500 dark:text-zinc-400",
			hide: "bg-zinc-400/10 text-zinc-500 dark:text-zinc-400",
			not_rsvpd: "bg-sky-500/10 text-sky-600 dark:bg-sky-400/10 dark:text-sky-400",
		},
	},
	defaultVariants: {
		variant: "default",
	},
});

export type Variant = VariantProps<typeof badgeVariants>["variant"];
