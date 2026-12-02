import { loadFont } from "@remotion/fonts";
import { staticFile, registerRoot } from "remotion";
import { RemotionRoot } from "./Root";
import "./globals.css";

(async () => {
  await loadFont({
    family: "Lora",
    url: staticFile("Lora.ttf"),
    weight: "400 700",
    display: "swap",
  });
  registerRoot(RemotionRoot);
})();
