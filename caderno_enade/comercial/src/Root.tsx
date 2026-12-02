import { Composition } from "remotion";
import { CommercialVideo } from "./Composition";

export const RemotionRoot: React.FC = () => {
  return (
    <Composition
      id="Commercial"
      component={CommercialVideo}
      durationInFrames={1800}
      fps={60}
      width={1920}
      height={1080}
    />
  );
};
