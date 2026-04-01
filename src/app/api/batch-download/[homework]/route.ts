import { NextRequest, NextResponse } from 'next/server';
import { readFile } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';
import archiver from 'archiver';

const UPLOAD_DIR = path.join(process.cwd(), 'uploads');
const DATA_FILE = path.join(process.cwd(), 'data', 'submissions.json');

async function getSubmissions(): Promise<any[]> {
  try {
    if (existsSync(DATA_FILE)) {
      const data = await readFile(DATA_FILE, 'utf-8');
      return JSON.parse(data);
    }
  } catch {}
  return [];
}

export async function GET(request: NextRequest, { params }: { params: Promise<{ homework: string }> }) {
  try {
    const { homework } = await params;
    const homeworkTitle = decodeURIComponent(homework);
    const submissions = await getSubmissions();
    const filtered = submissions.filter(s => s.homeworkTitle === homeworkTitle);
    
    if (filtered.length === 0) {
      return NextResponse.json({ error: '该作业暂无提交记录' }, { status: 404 });
    }

    const archive = archiver('zip', { zlib: { level: 5 } });
    const chunks: Buffer[] = [];

    archive.on('data', (chunk) => chunks.push(chunk));

    const archiveFinished = new Promise<ArrayBuffer>((resolve, reject) => {
      archive.on('end', () => resolve(Buffer.concat(chunks).buffer));
      archive.on('error', reject);
    });

    for (const submission of filtered) {
      const filePath = path.join(UPLOAD_DIR, submission.filePath);
      if (existsSync(filePath)) {
        const content = await readFile(filePath);
        archive.append(content, { name: submission.fileName });
      }
    }

    archive.finalize();
    const zipBuffer = await archiveFinished;

    return new Response(zipBuffer, {
      headers: {
        'Content-Type': 'application/zip',
        'Content-Disposition': `attachment; filename*=UTF-8''${encodeURIComponent(homeworkTitle)}.zip`,
        'Content-Length': zipBuffer.byteLength.toString()
      }
    });
  } catch (error) {
    console.error('Batch download error:', error);
    return NextResponse.json({ error: '批量下载失败' }, { status: 500 });
  }
}
