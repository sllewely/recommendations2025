<script lang="ts">
	let { color, url } = $props();

	// redesign (f6826f0) dashed button look
	let default_color_class =
		"border-dashed border-yellow-600 text-yellow-600 hover:border-solid dark:border-yellow-400 dark:text-yellow-400";
	let yellow_class =
		"border-dashed border-yellow-500 text-yellow-600 hover:border-solid dark:text-yellow-400";
	let blue_class = "border-dashed border-sky-500 text-sky-600 hover:border-solid dark:text-sky-400";
	let orange_class =
		"border-dashed border-orange-500 text-orange-600 hover:border-solid dark:text-orange-400";

	let color_class = default_color_class;
	if (color === "yellow") {
		color_class = yellow_class;
	} else if (color === "blue") {
		color_class = blue_class;
	} else if (color === "orange") {
		color_class = orange_class;
	} else if (color !== null) {
		console.warn("missing LinkButton color " + color);
	}
</script>

<a href={url}>
	<button class="{color_class} cursor-pointer border px-3 py-1.5 text-sm">
		<slot />
	</button>
</a>
