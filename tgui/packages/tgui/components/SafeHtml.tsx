import { memo, useMemo } from 'react';
import { sanitizeText } from 'tgui/sanitize';

type SafeHTMLProps = {
  html?: string | null;
  className?: string;
  advHtml?: boolean;
};

export const SafeHTML = memo(({ html, className, advHtml }: SafeHTMLProps) => {
  const sanitizedHTML = useMemo(
    () => sanitizeText(html ?? '', advHtml),
    [html],
  );

  return (
    <div
      className={className}
      // biome-ignore lint/security/noDangerouslySetInnerHtml: <Explicitly run through DomPurify>
      dangerouslySetInnerHTML={{ __html: sanitizedHTML }}
    />
  );
});
