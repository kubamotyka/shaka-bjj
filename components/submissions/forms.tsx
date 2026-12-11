import {
  reportTechnique,
  reportVideo,
  suggestVideo,
} from "@/app/submissions/actions";
import SubmissionForm from "@/components/submissions/submission-form";

export function SuggestVideoForm({ techniqueId }: { techniqueId: string }) {
  return (
    <SubmissionForm
      action={suggestVideo}
      hidden={{ technique_id: techniqueId }}
      submitLabel="Send suggestion"
      fields={[
        {
          kind: "url",
          name: "youtube_url",
          label: "YouTube link",
          required: true,
          placeholder: "https://www.youtube.com/watch?v=...",
          maxLength: 500,
          help: "Add a timestamp, for example &t=95s, to point at the exact moment.",
        },
        {
          kind: "textarea",
          name: "message",
          label: "Note (optional)",
          rows: 3,
          maxLength: 2000,
          help: "What makes this video useful?",
        },
      ]}
    />
  );
}

export function ReportVideoForm({ videoId }: { videoId: string }) {
  return (
    <SubmissionForm
      action={reportVideo}
      hidden={{ video_id: videoId }}
      submitLabel="Send report"
      fields={[
        {
          kind: "radio",
          name: "kind",
          label: "What is wrong?",
          defaultValue: "broken_link",
          options: [
            { value: "broken_link", label: "The link does not work" },
            {
              value: "incorrect_info",
              label: "Wrong video or misleading information",
            },
          ],
        },
        {
          kind: "textarea",
          name: "message",
          label: "Details",
          rows: 3,
          maxLength: 2000,
          help: "Optional for a broken link. Please explain if the video is wrong.",
        },
      ]}
    />
  );
}

export function ReportTechniqueForm({ techniqueId }: { techniqueId: string }) {
  return (
    <SubmissionForm
      action={reportTechnique}
      hidden={{ technique_id: techniqueId }}
      submitLabel="Send report"
      fields={[
        {
          kind: "textarea",
          name: "message",
          label: "What is wrong or missing?",
          required: true,
          rows: 4,
          maxLength: 2000,
        },
      ]}
    />
  );
}
