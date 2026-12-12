import scrollama from "scrollama";

type ScrollamaOptions = NonNullable<
  Parameters<ReturnType<typeof scrollama>["setup"]>[0]
>;

type StepEvent = {
  index: number;
  direction: "up" | "down";
};

type StepProgressEvent = {
  index: number;
  progress: number;
};

type StepObservers = {
  onEnter?: (event: StepEvent) => void;
  onProgress?: (event: StepProgressEvent) => void;
  onExit?: (event: StepEvent) => void;
};

export function observeSteps(
  steps: HTMLElement[],
  { onEnter, onProgress, onExit }: StepObservers,
  offset: ScrollamaOptions["offset"] = 0.5,
): () => void {
  const observer = scrollama().setup({
    step: steps,
    offset,
    progress: onProgress !== undefined,
  });

  if (onEnter) {
    observer.onStepEnter(({ index, direction }) => {
      onEnter({ index, direction: direction === "up" ? "up" : "down" });
    });
  }

  if (onProgress) {
    observer.onStepProgress(({ index, progress }) => {
      onProgress({ index, progress });
    });
  }

  if (onExit) {
    observer.onStepExit(({ index, direction }) => {
      onExit({ index, direction: direction === "up" ? "up" : "down" });
    });
  }

  return () => observer.destroy();
}
