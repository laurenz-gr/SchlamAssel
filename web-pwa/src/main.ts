import "./styles.css";
import { registerSW } from "virtual:pwa-register";
import { createApp } from "./ui/router";
import { menuScreen } from "./ui/screens/menu";
import { getLocale } from "./i18n";

registerSW({ immediate: true });

document.documentElement.lang = getLocale();

const root = document.getElementById("app");
if (root) {
  const app = createApp(root);
  app.go(menuScreen);
}
