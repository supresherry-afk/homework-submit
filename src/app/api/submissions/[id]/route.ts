import { NextRequest, NextResponse } from 'next/server';
import { readFile, writeFile, unlink } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';

const DATA_FILE = path.join(process.cwd(), 'data', 'submissions.json');
const UPLOAD_DIR = path.join(process.cwd(), 'uploads');

export async function DELETE(request: NextRequest, { params }: { params: Promise<{ id: string }> }) {
  try {
    const { id } = await params;
    if (!existsSync(DATA_FILE)) return NextResponse.json({ error: '记录不存在' }, { status: 404 });
    const data = JSON.parse(await readFile(DATA_FILE, 'utf-8'));
    const index = data.findIndex((s: any) => s.id === id);
    if (index === -1) return NextResponse.json({ error: '记录不存在' }, { status: 404 });
    try { await unlink(path.join(UPLOAD_DIR, data[index].filePath)); } catch {}
    data.splice(index, 1);
    await writeFile(DATA_FILE, JSON.stringify(data, null, 2));
    return NextResponse.json({ success: true });
  } catch {
    return NextResponse.json({ error: '删除失败' }, { status: 500 });
  }
}
