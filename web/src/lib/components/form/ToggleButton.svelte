<script lang="ts">
	/* Toggle Button
    * Used for selecting one of multiple

     */

	let { color, selected } = $props();

	// TODO: turn into color consts

	// redesign (f6826f0) filter-button look: dashed when off, solid + tinted when on
	const default_color_class =
		"border-dashed border-zinc-500 text-zinc-500 hover:border-solid dark:border-zinc-400 dark:text-zinc-400";
	const default_color_selected_class =
		"border-solid border-yellow-600 text-yellow-600 dark:border-yellow-400 dark:text-yellow-400";
	const yellow_class =
		"border-dashed border-yellow-500 text-yellow-600 hover:border-solid dark:text-yellow-400";
	const yellow_selected_class =
		"border-solid border-yellow-500 bg-yellow-500/10 text-yellow-600 dark:text-yellow-400";
	const blue_class =
		"border-dashed border-sky-500 text-sky-600 hover:border-solid dark:text-sky-400";
	const blue_selected_class =
		"border-solid border-sky-500 bg-sky-500/10 text-sky-600 dark:text-sky-400";
	const orange_class =
		"border-dashed border-orange-500 text-orange-600 hover:border-solid dark:text-orange-400";
	const orange_selected_class =
		"border-solid border-orange-500 bg-orange-500/10 text-orange-600 dark:text-orange-400";

	let color_class = $derived.by(() => {
		if (color === "yellow") return yellow_class;
		if (color === "blue") return blue_class;
		if (color === "orange") return orange_class;
		if (color !== null) console.warn("missing LinkButton color " + color);
		return default_color_class;
	});

	let color_selected_class = $derived.by(() => {
		if (color === "yellow") return yellow_selected_class;
		if (color === "blue") return blue_selected_class;
		if (color === "orange") return orange_selected_class;
		return default_color_selected_class;
	});
</script>

<button
	type="button"
	class="{selected ? color_selected_class : color_class} cursor-pointer border px-3 py-1.5 text-sm"
>
	<slot />
</button>
