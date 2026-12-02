import React from "react";
import {
  AbsoluteFill,
  Easing,
  interpolate,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";
import { Audio } from "@remotion/media";
import { Backdrop, BeatFlash, colors } from "./shared";
import { HookScene } from "./scenes/HookScene";
import { ProductScene } from "./scenes/ProductScene";
import { DetailScene } from "./scenes/DetailScene";
import { HardwareScene } from "./scenes/HardwareScene";
import { CreditsScene } from "./scenes/CreditsScene";
import { FinalScene } from "./scenes/FinalScene";

// Frames (60 fps). Cuts sit on beat grid: period ~0.49 s ≈ 29.4 frames
const S1 = { start: 0, end: 246 }; // 0.00–4.30 s — hook
const S2 = { start: 246, end: 510 }; // 4.30–8.78 s — product
const S3 = { start: 510, end: 805 }; // 8.78–13.20 s — product detail
const S4 = { start: 805, end: 1057 }; // 13.20–17.60 s — selos
const S5 = { start: 1057, end: 1363 }; // 17.60–22.02 s — credits
const S6 = { start: 1363, end: 1800 }; // 22.02–30.00 s — final

export const CommercialVideo: React.FC = () => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const progress = frame / 1800;

  return (
    <AbsoluteFill name="Commercial" style={{ background: colors.bg }}>
      <Audio
        src={staticFile("music.mp3")}
        trimBefore={157 * fps}
        durationInFrames={1800}
        volume={(f) => {
          const fadeIn = Math.min(1, f / 24);
          const fadeOut = interpolate(f, [1725, 1790], [1, 0], {
            extrapolateRight: "clamp",
            extrapolateLeft: "clamp",
            easing: Easing.bezier(0.4, 0, 1, 0.4),
          });
          return fadeIn * Math.max(fadeOut, 0);
        }}
      />

      <Backdrop />
      <BeatFlash />

      <HookScene start={S1.start} end={S1.end} />
      <ProductScene start={S2.start} end={S2.end} />
      <DetailScene start={S3.start} end={S3.end} />
      <HardwareScene start={S4.start} end={S4.end} />
      <CreditsScene start={S5.start} end={S5.end} />
      <FinalScene start={S6.start} end={S6.end} />

      {/* progress strip */}
      <div
        
        style={{
          position: "absolute",
          bottom: 0,
          left: 0,
          right: 0,
          height: 4,
          background: "rgba(239,231,210,0.10)",
        }}
      >
        <div
          style={{
            height: "100%",
            width: `${progress * 100}%`,
            background: colors.gold,
            boxShadow: "0 0 14px rgba(217,176,85,0.8)",
          }}
        />
      </div>
    </AbsoluteFill>
  );
};
