<script lang="ts">
	let { border_color, hover_color } = $props();
	let border_default = border_color ?? "border-transparent";
	let hover = hover_color ?? "";
</script>

<div
	class="p-5 border border-dashed {border_default} {hover} rounded-xl bg-zinc-100 dark:bg-zinc-700/50"
>
	<slot />
</div>
