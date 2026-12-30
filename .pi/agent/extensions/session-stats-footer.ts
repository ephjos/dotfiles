/**
 * Session Stats Footer - compact window metadata line.
 *
 * Left side:
 *   - total tokens used in the session (sum of usage.totalTokens on the branch)
 *   - context usage percentage (live, via ctx.getContextUsage())
 *   - generation tok/s (output tokens / generation time)
 *
 * Right side: active model + effort/thinking level + git branch.
 *
 * Rates reflect the most recent assistant response; while a response is
 * streaming, generation tok/s updates live from an estimated output-token
 * count (~4 chars/token) since providers only report usage at stream end.
 *
 * Also registers /session-stats for an on-demand detailed breakdown
 * (token splits, cost, message counts, session metadata) in an overlay.
 */

import { execSync } from "node:child_process";
import type { AssistantMessage } from "@earendil-works/pi-ai";
import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";
import { truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const RENDER_INTERVAL_MS = 500;

interface ResponseTiming {
	firstTokenMs: number | null;
}

interface LastRates {
	genTps: number | null;
	outputTokens: number;
}

function fmtTokens(n: number): string {
	if (n < 1000) return `${n}`;
	if (n < 1_000_000) return `${(n / 1000).toFixed(1)}k`;
	return `${(n / 1_000_000).toFixed(2)}M`;
}

/** Footer token format: always two decimal places (e.g. 45.67k). */
function fmtTokensFooter(n: number): string {
	if (n < 1000) return `${n}`;
	if (n < 1_000_000) return `${(n / 1000).toFixed(2)}k`;
	return `${(n / 1_000_000).toFixed(2)}M`;
}

// Rates render as fixed-width, floored whole numbers so the footer stops
// twitching as digits change. The numeric field is left-aligned in
// TPS_WIDTH (8) chars, so each rate segment is a constant width.
const TPS_WIDTH = 8;

function fmtTps(tps: number | null): string {
	if (tps == null || !Number.isFinite(tps)) return "--".padEnd(TPS_WIDTH);
	return Math.floor(Math.max(0, tps)).toString().padEnd(TPS_WIDTH);
}

/** Rough output-token estimate for a partial assistant message (~4 chars/token). */
function estimateOutputTokens(partial: AssistantMessage): number {
	let chars = 0;
	for (const block of partial.content) {
		if (block.type === "text") chars += block.text.length;
		else if (block.type === "thinking") chars += block.thinking.length;
		else if (block.type === "toolCall") {
			try {
				chars += JSON.stringify(block.arguments ?? {}).length;
			} catch {
				/* ignore */
			}
		}
	}
	return Math.ceil(chars / 4);
}

function isAssistant(msg: { role: string } | undefined): msg is AssistantMessage {
	return msg?.role === "assistant";
}

function fmtDuration(ms: number): string {
	const totalSec = Math.max(0, Math.floor(ms / 1000));
	const h = Math.floor(totalSec / 3600);
	const m = Math.floor((totalSec % 3600) / 60);
	const s = totalSec % 60;
	if (h > 0) return `${h}h ${String(m).padStart(2, "0")}m`;
	if (m > 0) return `${m}m ${String(s).padStart(2, "0")}s`;
	return `${s}s`;
}

function fmtExact(n: number): string {
	return n.toLocaleString("en-US");
}

function getGitBranch(cwd: string): string | null {
	try {
		return execSync("git rev-parse --abbrev-ref HEAD", { cwd, stdio: ["ignore", "pipe", "ignore"] })
			.toString()
			.trim();
	} catch {
		return null;
	}
}

interface SessionStats {
	modelName: string;
	thinkingLevel: string;
	startedAt: Date | null;
	contextTokens: number | null;
	contextWindow: number;
	totalTokens: number;
	input: number;
	output: number;
	cacheRead: number;
	cacheWrite: number;
	costTotal: number | null;
	userMessages: number;
	assistantMessages: number;
	toolCalls: number;
	toolResults: number;
	lastGenTps: number | null;
	lastOutputTokens: number;
	branch: string | null;
	cwd: string;
	sessionFile: string;
}

function collectStats(ctx: ExtensionContext, last: LastRates): SessionStats {
	let totalTokens = 0;
	let input = 0;
	let output = 0;
	let cacheRead = 0;
	let cacheWrite = 0;
	let costTotal = 0;
	let hasCost = false;
	let userMessages = 0;
	let assistantMessages = 0;
	let toolCalls = 0;
	let toolResults = 0;

	for (const e of ctx.sessionManager.getBranch()) {
		if (e.type === "toolResult") {
			toolResults++;
			continue;
		}
		if (e.type !== "message") continue;
		const msg = e.message as { role?: string };
		if (msg.role === "user") userMessages++;
		if (!isAssistant(msg)) continue;
		assistantMessages++;
		const u = msg.usage;
		totalTokens += u.totalTokens ?? u.input + u.output + u.cacheRead + u.cacheWrite;
		input += u.input;
		output += u.output;
		cacheRead += u.cacheRead;
		cacheWrite += u.cacheWrite;
		if (u.cost?.total != null) {
			hasCost = true;
			costTotal += u.cost.total;
		}
		for (const block of msg.content) {
			if (block.type === "toolCall") toolCalls++;
		}
	}

	const usage = ctx.getContextUsage();
	const header = ctx.sessionManager.getHeader() as { timestamp?: string } | undefined;

	return {
		modelName: ctx.model?.id ?? "no-model",
		thinkingLevel: ctx.thinkingLevel ?? "off",
		startedAt: header?.timestamp ? new Date(header.timestamp) : null,
		contextTokens: usage?.tokens ?? null,
		contextWindow: usage?.contextWindow ?? ctx.model?.contextWindow ?? 0,
		totalTokens,
		input,
		output,
		cacheRead,
		cacheWrite,
		costTotal: hasCost ? costTotal : null,
		userMessages,
		assistantMessages,
		toolCalls,
		toolResults,
		lastGenTps: last.genTps,
		lastOutputTokens: last.outputTokens,
		branch: getGitBranch(ctx.cwd),
		cwd: ctx.cwd,
		sessionFile: ctx.sessionManager.getSessionFile() ?? "unknown",
	};
}

function formatStats(s: SessionStats): string[] {
	const ctxPct =
		s.contextTokens != null && s.contextWindow > 0
			? `${fmtExact(s.contextTokens)} / ${fmtExact(s.contextWindow)} (${Math.round((s.contextTokens / s.contextWindow) * 100)}%)`
			: "--";
	const lines = [
		`Session: ${s.sessionFile}`,
		`Cwd: ${s.cwd}`,
		s.branch ? `Branch: ${s.branch}` : null,
		s.startedAt
			? `Started: ${s.startedAt.toLocaleString()} (${fmtDuration(Date.now() - s.startedAt.getTime())} ago)`
			: "Started: unknown",
		`Model: ${s.modelName} (thinking: ${s.thinkingLevel})`,
		"",
		`Context: ${ctxPct}`,
		`Total tokens: ${fmtExact(s.totalTokens)} (${fmtTokens(s.totalTokens)})`,
		`  input: ${fmtExact(s.input)}`,
		`  output: ${fmtExact(s.output)}`,
		`  cache read: ${fmtExact(s.cacheRead)}`,
		`  cache write: ${fmtExact(s.cacheWrite)}`,
		s.costTotal != null ? `  cost: $${s.costTotal.toFixed(4)}` : null,
		"",
		`User messages: ${s.userMessages}`,
		`Assistant messages: ${s.assistantMessages}`,
		`Tool calls: ${s.toolCalls}`,
		`Tool results: ${s.toolResults}`,
		"",
		s.lastGenTps != null
			? `Last generation: ${Math.floor(s.lastGenTps)} tok/s (${fmtExact(s.lastOutputTokens)} output tokens)`
			: "Last generation: --",
	];
	return lines.filter((l): l is string => l !== null);
}

export default function (pi: ExtensionAPI) {
	let timer: ReturnType<typeof setInterval> | undefined;
	let timing: ResponseTiming | null = null;
	let currentPartial: AssistantMessage | null = null;
	let last: LastRates = { genTps: null, outputTokens: 0 };

	function clearTimer(): void {
		if (timer) clearInterval(timer);
		timer = undefined;
	}

	pi.on("session_start", (_event, ctx) => {
		timing = null;
		last = { genTps: null, outputTokens: 0 };
		clearTimer();

		if (ctx.mode !== "tui") return;

		ctx.ui.setFooter((tui, theme, footerData) => {
			const unsubBranch = footerData.onBranchChange(() => tui.requestRender());
			timer = setInterval(() => tui.requestRender(), RENDER_INTERVAL_MS);

			return {
				dispose() {
					unsubBranch();
					clearTimer();
				},
				invalidate() {},
				render(width: number): string[] {
					// Total tokens used in the session (current branch).
					let totalTokens = 0;
					for (const e of ctx.sessionManager.getBranch()) {
						if (e.type === "message" && isAssistant(e.message as { role?: string })) {
							const u = (e.message as AssistantMessage).usage;
							totalTokens +=
								u.totalTokens ?? u.input + u.output + u.cacheRead + u.cacheWrite;
						}
					}

					// Live context usage (percent only in the footer).
					const usage = ctx.getContextUsage();
					const ctxTokens = usage?.tokens;
					const ctxWindow = usage?.contextWindow ?? ctx.model?.contextWindow ?? 0;
					const ctxStr =
						ctxTokens != null && ctxWindow > 0
							? `ctx ${Math.round((ctxTokens / ctxWindow) * 100)}%`
							: "ctx --%";

					// Generation rate: live estimate while streaming, otherwise last response.
					let genTps = last.genTps;

					const now = Date.now();
					if (timing?.firstTokenMs != null) {
						// Streaming: live generation rate from estimated tokens so far.
						const partial = currentPartial;
						if (partial) {
							const est = Math.max(estimateOutputTokens(partial), last.outputTokens);
							const genMs = now - timing.firstTokenMs;
							if (genMs > 0) genTps = est / (genMs / 1000);
						}
					}

					// One uniform muted-gray color for the whole footer.
					const leftText = `${ctxStr} · tok ${fmtTokensFooter(totalTokens)} · tok/s ${fmtTps(genTps)}`;
					const left = theme.fg("muted", leftText);

					const branch = footerData.getGitBranch();
					const model = ctx.model?.id ?? "no-model";
					// Mirror the built-in footer: show the effort level for reasoning-capable models.
					let modelLabel = model;
					if (ctx.model?.reasoning) {
						const level = ctx.thinkingLevel || "off";
						modelLabel += level === "off" ? " • thinking off" : ` • ${level}`;
					}
					const right = theme.fg("muted", `${modelLabel}${branch ? ` (${branch})` : ""}`);

					const gap = Math.max(1, width - visibleWidth(left) - visibleWidth(right));
					return [truncateToWidth(left + " ".repeat(gap) + right, width)];
				},
			};
		});
	});

	pi.on("session_shutdown", () => {
		clearTimer();
	});

	pi.registerCommand("session-stats", {
		description: "Show detailed session statistics (tokens, context, cost, messages)",
		handler: async (_args, ctx) => {
			const stats = collectStats(ctx, last);
			const lines = formatStats(stats);

			if (ctx.mode === "tui") {
				await ctx.ui.custom<void>((_tui, theme, _keybindings, done) => ({
					render(width: number): string[] {
						return [
							theme.fg("accent", "Session Stats"),
							...lines.map((line) => theme.fg("muted", line)),
							theme.fg("dim", "press any key to close"),
						].map((line) => truncateToWidth(line, width));
					},
					handleInput(): void {
						done();
					},
					invalidate(): void {},
				}));
			} else {
				ctx.ui.notify(lines.join("\n"), "info");
			}
		},
	});

	pi.on("message_start", async (event) => {
		if (!isAssistant(event.message)) return;
		timing = { firstTokenMs: null };
		currentPartial = null;
	});

	pi.on("message_update", async (event) => {
		if (!timing) return;
		const partial = event.assistantMessageEvent?.partial;
		if (partial) currentPartial = partial;
		if (timing.firstTokenMs == null) timing.firstTokenMs = Date.now();
	});

	pi.on("message_end", async (event) => {
		const msg = event.message;
		if (!isAssistant(msg) || !timing) return;

		const endMs = Date.now();
		const firstTokenMs = timing.firstTokenMs ?? endMs;
		const genMs = endMs - firstTokenMs;
		const u = msg.usage;

		if (genMs > 0 && u.output > 0) {
			last.genTps = u.output / (genMs / 1000);
		}
		last.outputTokens = u.output;

		timing = null;
		currentPartial = null;
	});
}