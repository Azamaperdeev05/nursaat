
import React from 'react';

interface TagProps {
  text: string;
}

export const Tag: React.FC<TagProps> = ({ text }) => {
  return (
    <span className="bg-islamic-green/20 text-islamic-green text-xs font-medium px-3 py-1 rounded-full border border-islamic-green/30">
      #{text}
    </span>
  );
};