import { el } from "./dom";

export interface ShellOptions {
  title?: string;
  right?: Node | null;
  body: Node | Node[];
  actions?: Node[] | null;
}

export function shell(opts: ShellOptions): HTMLElement {
  const children: Node[] = [];
  if (opts.title != null || opts.right != null) {
    children.push(
      el("header", { class: "topbar" }, [
        el("h1", { class: "topbar-title", text: opts.title ?? "" }),
        opts.right ?? el("span")
      ])
    );
  }
  const body = Array.isArray(opts.body) ? opts.body : [opts.body];
  children.push(el("main", { class: "content" }, body));
  if (opts.actions && opts.actions.length) {
    children.push(el("footer", { class: "actions" }, opts.actions));
  }
  return el("div", { class: "screen" }, children);
}

export function button(
  label: string,
  onClick: () => void,
  opts: { primary?: boolean; disabled?: boolean; class?: string } = {}
): HTMLElement {
  const cls = ["btn"];
  if (opts.primary) cls.push("btn-primary");
  if (opts.class) cls.push(opts.class);
  const props: Record<string, unknown> = { class: cls.join(" "), type: "button", text: label, onclick: onClick };
  if (opts.disabled) props.disabled = "disabled";
  return el("button", props);
}

export function stepper(value: number, onChange: (next: number) => void, min: number, max: number): HTMLElement {
  const valSpan = el("span", { class: "stepper-value", text: String(value) });
  const dec = button("−", () => onChange(Math.max(min, value - 1)), { class: "stepper-btn" });
  const inc = button("+", () => onChange(Math.min(max, value + 1)), { class: "stepper-btn" });
  if (value <= min) dec.setAttribute("disabled", "disabled");
  if (value >= max) inc.setAttribute("disabled", "disabled");
  return el("div", { class: "stepper" }, [dec, valSpan, inc]);
}
