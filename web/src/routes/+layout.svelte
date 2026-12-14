<script lang="ts">
	import Header from "$lib/components/Header.svelte";
	import Footer from "$lib/components/Footer.svelte";
	import HexBackground from "$lib/components/HexBackground.svelte";
	import "../app.css";
	import { current_user, isSignedIn } from "$lib/state/current_user.svelte.js";
	import { onMount } from "svelte";
	import { afterNavigate } from "$app/navigation";
	import { checkAndShowPendingToasts } from "$lib/state/toast.svelte.js";
	import { Toaster } from "$lib/components/ui/sonner";
	import { global } from "$lib/state/global.svelte";
	import { faro } from "@grafana/faro-web-sdk";

	let { children, data } = $props();

	if (data.current_user_id) {
		current_user.id = data.current_user_id;
	}

	if (data.calendar_url) {
		global.calendarUrl = data.calendar_url;
	}
	global.groups = data.groups;

	onMount(() => {});

	// Keep the Faro user in sync with sign in / sign out
	$effect(() => {
		if (isSignedIn()) {
			faro.api?.setUser({
				id: String(current_user.id),
				fullName: data.current_name ?? undefined,
			});
		} else {
			faro.api?.resetUser();
		}
	});

	afterNavigate(({ to }) => {
		// Tag Faro signals with the route pattern (e.g. /events/[id]) instead of the raw URL
		faro.api?.setView({ name: to?.route?.id ?? to?.url?.pathname ?? "" });
		checkAndShowPendingToasts();
	});
</script>

<svelte:head>
	<title>Bumblebeans</title>
</svelte:head>

<div class="app dark:bg-zinc-800 dark:text-zinc-100">
	<!-- light pastel honeycomb behind every page; its colors are light-only -->
	<HexBackground class="fixed inset-0 -z-10 dark:hidden" />
	<Header />

	<Toaster closeButton={true} richColors={true} />
	<main>
		{@render children()}
	</main>
	<Footer />
</div>

<style>
	.app {
		display: flex;
		flex-direction: column;
		min-height: 100vh;
	}

	main {
		flex: 1;
		display: flex;
		flex-direction: column;
		padding: 1rem;
		width: 100%;
		max-width: 64rem;
		margin: 0 auto;
		box-sizing: border-box;
	}
</style>
