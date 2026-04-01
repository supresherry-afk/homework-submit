import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "学生作业提交系统", description: "在线提交和管理学生作业" };
export default function RootLayout({ children }: { children: React.ReactNode }) {
  return <html lang="zh-CN"><body className="antialiased">{children}</body></html>;
}
