    
    // 返回所有分数
    const scores: Record<string, Record<string, number>> = {};
    for (const s of submissions) {
      if (!scores[s.studentName]) scores[s.studentName] = {};
      if (s.score !== undefined) scores[s.studentName][s.homeworkTitle] = s.score;
    }
    
    return NextResponse.json({ scores });
  } catch {
    return NextResponse.json({ error: '获取分数失败' }, { status: 500 });
  }
}

// 设置分数（管理员）
export async function POST(request: NextRequest) {
  try {
    const { studentName, homeworkTitle, score } = await request.json();
    
    if (!studentName || !homeworkTitle || score === undefined) {
      return NextResponse.json({ error: '参数不完整' }, { status: 400 });
    }
    
    const submissions = await getSubmissions();
    const index = submissions.findIndex(
      s => s.studentName === studentName && s.homeworkTitle === homeworkTitle
    );
    
    if (index === -1) {
      return NextResponse.json({ error: '提交记录不存在' }, { status: 404 });
    }
    
    submissions[index].score = Number(score);
    await saveSubmissions(submissions);
    
    return NextResponse.json({ success: true, message: '分数已保存' });
  } catch {
    return NextResponse.json({ error: '保存分数失败' }, { status: 500 });
  }
}
EOF

# 2. 更新主页面（添加分数显示和录入）
cat > /home/ubuntu/src/app/page.tsx << 'ENDOFFILE'
'use client';
import { useState, useEffect } from 'react';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Textarea } from '@/components/ui/textarea';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Badge } from '@/components/ui/badge';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from '@/components/ui/dialog';
import { Upload, FileText, CheckCircle2, Clock, LogOut, LogIn, Download, Settings, FolderDown, KeyRound, Star, Edit2 } from 'lucide-react';

const STUDENTS = [
  { name: '韩炳凡', id: '202240608136', className: '23大数据' },
  { name: '伊文金', id: '202340408101', className: '23大数据' },
  { name: '赵旭阳', id: '202340408102', className: '23大数据' },
  { name: '巨年曜', id: '202340408103', className: '23大数据' },
  { name: '陈永庆', id: '202340408104', className: '23大数据' },
  { name: '胡承润', id: '202340408105', className: '23大数据' },
  { name: '马雲翔', id: '202340408106', className: '23大数据' },
  { name: '方若', id: '202340408107', className: '23大数据' },
  { name: '王强', id: '202340408108', className: '23大数据' },
  { name: '李士煜', id: '202340408109', className: '23大数据' },
  { name: '厉国祎', id: '202340408110', className: '23大数据' },
  { name: '罗宇诚', id: '202340408111', className: '23大数据' },
  { name: '赵志康', id: '202340408112', className: '23大数据' },
  { name: '雷凌峰', id: '202340408113', className: '23大数据' },
  { name: '黄诗海', id: '202340408114', className: '23大数据' },
  { name: '高静怡', id: '202340408115', className: '23大数据' },
  { name: '廖紫豪', id: '202340408116', className: '23大数据' },
  { name: '刘宇溪', id: '202340408117', className: '23大数据' },
  { name: '何思炎', id: '202340408118', className: '23大数据' },
  { name: '余训俊', id: '202340408119', className: '23大数据' },
  { name: '徐梦洁', id: '202340408120', className: '23大数据' },
  { name: '陈一帆', id: '202340408122', className: '23大数据' },
  { name: '谈文昊', id: '202340408124', className: '23大数据' },
  { name: '胡航', id: '202340408125', className: '23大数据' },
  { name: '祝心怡', id: '202340408126', className: '23大数据' },
  { name: '何章越', id: '202340408127', className: '23大数据' },
  { name: '胡倩', id: '202340408128', className: '23大数据' },
  { name: '任天石', id: '202340408129', className: '23大数据' },
  { name: '程宇贤', id: '202340408130', className: '23大数据' },
  { name: '段锐航', id: '202340408131', className: '23大数据' },
  { name: '万伟', id: '202340408132', className: '23大数据' },
  { name: '段辉杨', id: '202340408133', className: '23大数据' },
  { name: '陈雪莲', id: '202340408134', className: '23大数据' },
  { name: '陈叙言', id: '202340408135', className: '23大数据' },
  { name: '邓春燕', id: '202340408136', className: '23大数据' },
  { name: '陈叶', id: '202340408137', className: '23大数据' },
  { name: '候睿琦', id: '202340408138', className: '23大数据' },
  { name: '刘锦刚', id: '202340408139', className: '23大数据' },
  { name: '葛雨彤', id: '202340408140', className: '23大数据' },
  { name: '王强', id: '202340408141', className: '23大数据' },
  { name: '彭华建', id: '202340408142', className: '23大数据' },
  { name: '舒浩天', id: '202340408143', className: '23大数据' },
  { name: '吴新宇', id: '202340408144', className: '23大数据' },
  { name: '陈果', id: '202340408145', className: '23大数据' },
  { name: '魏志成', id: '202340408146', className: '23大数据' },
  { name: '童荣林', id: '202340408147', className: '23大数据' },
  { name: '陈星昭', id: '202340408148', className: '23大数据' },
  { name: '杨家乐', id: '202340408149', className: '23大数据' },
  { name: '吴欣雨', id: '202340408150', className: '23大数据' },
  { name: '龚宇鑫', id: '202340506342', className: '23大数据' },
  { name: '卢锦雪', id: '202341102144', className: '23大数据' },
];

const HOMEWORK_LIST = ['第1次作业', '第2次作业', '第3次作业', '第4次作业', '第5次作业', '第6次作业', '第7次作业', '第8次作业'];
const MAX_FILE_SIZE = 10 * 1024 * 1024;

interface Submission { id: string; studentName: string; studentId: string; className: string; homeworkTitle: string; description: string; fileName: string; filePath: string; submittedAt: string; score?: number; }
interface User { name: string; id: string; className: string; }

function StatusCell({ submitted, score, isAdmin, onEditScore }: { submitted: boolean; score?: number; isAdmin: boolean; onEditScore?: () => void }) {
  if (!submitted) return <div className="w-5 h-5 rounded-full bg-red-400" title="未提交" />;
  
  const scoreColor = score === undefined ? 'bg-gray-400' : score >= 80 ? 'bg-green-500' : score >= 60 ? 'bg-yellow-500' : 'bg-orange-500';
  
  return (
    <div 
      className={`w-5 h-5 rounded-full ${scoreColor} flex items-center justify-center cursor-${isAdmin ? 'pointer' : 'default'}`}
      title={score !== undefined ? `分数: ${score}` : '已提交，未评分'}
      onClick={isAdmin && onEditScore ? onEditScore : undefined}
    >
      {score !== undefined && <span className="text-[8px] text-white font-bold">{score}</span>}
    </div>
  );
}

export default function Page() {
  const [user, setUser] = useState<User | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [showLogin, setShowLogin] = useState(false);
  const [loginType, setLoginType] = useState<'student' | 'admin'>('student');
  const [loginForm, setLoginForm] = useState({ studentId: '', password: '' });
  const [loginLoading, setLoginLoading] = useState(false);
  const [loginError, setLoginError] = useState('');
  const [form, setForm] = useState({ homeworkTitle: '', description: '' });
  const [file, setFile] = useState<File | null>(null);
  const [loading, setLoading] = useState(false);
  const [msg, setMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [list, setList] = useState<Submission[]>([]);
  const [scores, setScores] = useState<Record<string, Record<string, number>>>({});
  const [adminFilter, setAdminFilter] = useState('');
  const [showPasswordDialog, setShowPasswordDialog] = useState(false);
  const [passwordForm, setPasswordForm] = useState({ oldPassword: '', newPassword: '', confirmPassword: '' });
  const [passwordLoading, setPasswordLoading] = useState(false);
  const [passwordMsg, setPasswordMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [isFirstLogin, setIsFirstLogin] = useState(false);
  const [showScoreDialog, setShowScoreDialog] = useState(false);
  const [editingScore, setEditingScore] = useState({ studentName: '', homeworkTitle: '', score: '' });

  useEffect(() => {
    const savedUser = localStorage.getItem('homework_user');
    const savedIsAdmin = localStorage.getItem('homework_is_admin');
    if (savedUser) setUser(JSON.parse(savedUser));
    if (savedIsAdmin === 'true') setIsAdmin(true);
    fetchList();
  }, []);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoginLoading(true);
    setLoginError('');
    try {
      const endpoint = loginType === 'admin' ? '/api/admin/login' : '/api/login';
      const res = await fetch(endpoint, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(loginForm) });
      const data = await res.json();
      if (res.ok) {
        if (loginType === 'admin') { setIsAdmin(true); localStorage.setItem('homework_is_admin', 'true'); setShowLogin(false); }
        else { setUser(data.student); localStorage.setItem('homework_user', JSON.stringify(data.student)); if (data.isFirstLogin) { setIsFirstLogin(true); setShowPasswordDialog(true); } setShowLogin(false); }
        setLoginForm({ studentId: '', password: '' });
      } else { setLoginError(data.error); }
    } catch { setLoginError('网络错误'); }
    setLoginLoading(false);
  };

  const handleLogout = () => { setUser(null); setIsAdmin(false); setIsFirstLogin(false); localStorage.removeItem('homework_user'); localStorage.removeItem('homework_is_admin'); setForm({ homeworkTitle: '', description: '' }); setFile(null); setMsg(null); };

  const handleChangePassword = async (e: React.FormEvent) => {
    e.preventDefault();
    if (passwordForm.newPassword !== passwordForm.confirmPassword) { setPasswordMsg({ type: 'error', text: '两次密码不一致' }); return; }
    if (passwordForm.newPassword.length < 6) { setPasswordMsg({ type: 'error', text: '密码至少6位' }); return; }
    setPasswordLoading(true);
    try {
      const res = await fetch('/api/change-password', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ studentId: user?.id, oldPassword: passwordForm.oldPassword, newPassword: passwordForm.newPassword }) });
      const data = await res.json();
      if (res.ok) { setPasswordMsg({ type: 'success', text: '密码修改成功' }); setTimeout(() => { setShowPasswordDialog(false); setIsFirstLogin(false); setPasswordForm({ oldPassword: '', newPassword: '', confirmPassword: '' }); setPasswordMsg(null); }, 1500); }
      else { setPasswordMsg({ type: 'error', text: data.error }); }
    } catch { setPasswordMsg({ type: 'error', text: '网络错误' }); }
    setPasswordLoading(false);
  };

  const onHomeworkChange = (e: React.ChangeEvent<HTMLSelectElement>) => { setForm(prev => ({ ...prev, homeworkTitle: e.target.value })); setMsg(null); };
  const onChange = (e: React.ChangeEvent<HTMLTextAreaElement>) => setForm(p => ({ ...p, [e.target.name]: e.target.value }));
  const onFileChange = (e: React.ChangeEvent<HTMLInputElement>) => { const f = e.target.files?.[0]; if (f?.size && f.size > MAX_FILE_SIZE) return setMsg({ type: 'error', text: '文件不能超过10MB' }); setFile(f || null); setMsg(null); };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return setMsg({ type: 'error', text: '请先登录' });
    if (!file || !form.homeworkTitle) return setMsg({ type: 'error', text: '请选择作业次数并上传文件' });
    setLoading(true);
    try {
      const fd = new FormData();
      fd.append('studentName', user.name); fd.append('studentId', user.id); fd.append('className', user.className);
      fd.append('homeworkTitle', form.homeworkTitle); fd.append('description', form.description); fd.append('file', file);
      const r = await fetch('/api/submit', { method: 'POST', body: fd });
      const d = await r.json();
      if (r.ok) { setMsg({ type: 'success', text: d.message }); setForm({ homeworkTitle: '', description: '' }); setFile(null); fetchList(); }
      else setMsg({ type: 'error', text: d.error });
    } catch { setMsg({ type: 'error', text: '网络错误' }); }
    setLoading(false);
  };

  const fetchList = async () => {
    try {
      const r = await fetch('/api/submissions');
      const d = await r.json();
      if (r.ok) {
        setList(d.submissions || []);
        // 获取分数
        const scoresData: Record<string, Record<string, number>> = {};
        for (const s of d.submissions || []) {
          if (!scoresData[s.studentName]) scoresData[s.studentName] = {};
          if (s.score !== undefined) scoresData[s.studentName][s.homeworkTitle] = s.score;
        }
        setScores(scoresData);
      }
    } catch {}
  };

  const getStudentStatus = (studentName: string, homeworkTitle: string) => list.some(s => s.studentName === studentName && s.homeworkTitle === homeworkTitle);
  const getStudentScore = (studentName: string, homeworkTitle: string) => scores[studentName]?.[homeworkTitle];
  const stats = HOMEWORK_LIST.map(hw => ({ title: hw, submitted: list.filter(s => s.homeworkTitle === hw).length, total: STUDENTS.length }));

  const handleDownload = async (filePath: string, fileName: string) => {
    try { const response = await fetch(`/api/download/${encodeURIComponent(filePath)}`); if (!response.ok) { alert('文件下载失败'); return; } const blob = await response.blob(); const url = window.URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = fileName; document.body.appendChild(a); a.click(); document.body.removeChild(a); window.URL.revokeObjectURL(url); } catch { alert('下载失败'); }
  };

  const handleBatchDownload = async (homeworkTitle: string) => {
    try { const response = await fetch(`/api/batch-download/${encodeURIComponent(homeworkTitle)}`); if (!response.ok) { alert('批量下载失败'); return; } const blob = await response.blob(); const url = window.URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = `${homeworkTitle}.zip`; document.body.appendChild(a); a.click(); document.body.removeChild(a); window.URL.revokeObjectURL(url); } catch { alert('批量下载失败'); }
  };

  const openScoreDialog = (studentName: string, homeworkTitle: string) => {
    const currentScore = getStudentScore(studentName, homeworkTitle);
    setEditingScore({ studentName, homeworkTitle, score: currentScore !== undefined ? String(currentScore) : '' });
    setShowScoreDialog(true);
  };

  const handleSaveScore = async () => {
    const score = parseInt(editingScore.score);
    if (isNaN(score) || score < 0 || score > 100) {
      alert('请输入0-100的分数');
      return;
    }
    try {
      const res = await fetch('/api/score', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          studentName: editingScore.studentName,
          homeworkTitle: editingScore.homeworkTitle,
          score
        })
      });
      if (res.ok) {
        setShowScoreDialog(false);
        fetchList();
      } else {
        alert('保存失败');
      }
    } catch {
      alert('网络错误');
    }
  };

  const filteredList = adminFilter ? list.filter(s => s.homeworkTitle === adminFilter) : list;

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-purple-50 p-4">
      <div className="max-w-7xl mx-auto py-8">
        <div className="flex justify-between items-center mb-6">
          <h1 className="text-3xl font-bold text-transparent bg-clip-text bg-gradient-to-r from-blue-600 to-purple-600">23大数据 作业提交系统 v2</h1>
          <div className="flex items-center gap-4">
            {isAdmin && <Badge className="bg-purple-600 text-white px-3 py-1">管理员</Badge>}
            {user && <><span className="text-sm">欢迎，<strong>{user.name}</strong> ({user.id})</span><Button variant="outline" size="sm" onClick={() => { setUser(null); localStorage.removeItem('homework_user'); }}><LogOut className="w-4 h-4 mr-1"/>退出学生登录</Button></>}
            <Button variant="outline" size="sm" onClick={handleLogout}><LogOut className="w-4 h-4 mr-1"/>退出</Button>
          </div>
        </div>
        {showLogin && (
          <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
            <Card className="w-full max-w-md shadow-xl">
              <CardHeader><CardTitle>{loginType === 'admin' ? '管理员登录' : '学生登录'}</CardTitle><CardDescription>{loginType === 'admin' ? '请输入管理员账号密码' : '请输入学号和密码登录'}</CardDescription></CardHeader>
              <CardContent>
                <div className="flex gap-2 mb-4"><Button variant={loginType === 'student' ? 'default' : 'outline'} className="flex-1" onClick={() => setLoginType('student')}>学生登录</Button><Button variant={loginType === 'admin' ? 'default' : 'outline'} className="flex-1" onClick={() => setLoginType('admin')}>管理员登录</Button></div>
                <form onSubmit={handleLogin} className="space-y-4">
                  <div><Label>{loginType === 'admin' ? '管理员账号' : '学号'}</Label><Input value={loginForm.studentId} onChange={e => setLoginForm(prev => ({ ...prev, studentId: e.target.value }))} placeholder={loginType === 'admin' ? '请输入管理员账号' : '请输入学号'} required /></div>
                  <div><Label>密码</Label><Input type="password" value={loginForm.password} onChange={e => setLoginForm(prev => ({ ...prev, password: e.target.value }))} placeholder={loginType === 'admin' ? '请输入管理员密码' : '默认密码为学号后6位'} required /></div>
                  {loginError && <Alert variant="destructive"><AlertDescription>{loginError}</AlertDescription></Alert>}
                  <div className="flex gap-2"><Button type="button" variant="outline" className="flex-1" onClick={() => { setShowLogin(false); setLoginError(''); }}>取消</Button><Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={loginLoading}>{loginLoading ? '登录中...' : '登录'}</Button></div>
                </form>
              </CardContent>
            </Card>
          </div>
        )}
        <Dialog open={showPasswordDialog} onOpenChange={setShowPasswordDialog}>
          <DialogContent>
            <DialogHeader><DialogTitle className="flex items-center gap-2"><KeyRound className="w-5 h-5" />{isFirstLogin ? '首次登录，请修改密码' : '修改密码'}</DialogTitle><DialogDescription>{isFirstLogin ? '为了账户安全，请修改默认密码' : '请输入原密码和新密码'}</DialogDescription></DialogHeader>
            <form onSubmit={handleChangePassword} className="space-y-4">
              <div><Label>原密码</Label><Input type="password" value={passwordForm.oldPassword} onChange={e => setPasswordForm(prev => ({ ...prev, oldPassword: e.target.value }))} placeholder="请输入原密码" required /></div>
              <div><Label>新密码</Label><Input type="password" value={passwordForm.newPassword} onChange={e => setPasswordForm(prev => ({ ...prev, newPassword: e.target.value }))} placeholder="请输入新密码（至少6位）" required /></div>
              <div><Label>确认新密码</Label><Input type="password" value={passwordForm.confirmPassword} onChange={e => setPasswordForm(prev => ({ ...prev, confirmPassword: e.target.value }))} placeholder="请再次输入新密码" required /></div>
              {passwordMsg && <Alert variant={passwordMsg.type === 'error' ? 'destructive' : 'default'}><AlertDescription>{passwordMsg.text}</AlertDescription></Alert>}
              <div className="flex gap-2">{!isFirstLogin && <Button type="button" variant="outline" className="flex-1" onClick={() => setShowPasswordDialog(false)}>取消</Button>}<Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={passwordLoading}>{passwordLoading ? '修改中...' : '确认修改'}</Button></div>
            </form>
          </DialogContent>
        </Dialog>
        <Dialog open={showScoreDialog} onOpenChange={setShowScoreDialog}>
          <DialogContent>
            <DialogHeader><DialogTitle className="flex items-center gap-2"><Star className="w-5 h-5 text-yellow-500" />录入分数</DialogTitle><DialogDescription>学生：{editingScore.studentName} | 作业：{editingScore.homeworkTitle}</DialogDescription></DialogHeader>
            <div className="space-y-4">
              <div><Label>分数（0-100）</Label><Input type="number" min="0" max="100" value={editingScore.score} onChange={e => setEditingScore(prev => ({ ...prev, score: e.target.value }))} placeholder="请输入分数" /></div>
              <div className="flex gap-2"><Button variant="outline" className="flex-1" onClick={() => setShowScoreDialog(false)}>取消</Button><Button className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" onClick={handleSaveScore}>保存</Button></div>
            </div>
          </DialogContent>
        </Dialog>
        <Card className="shadow-xl mb-6">
          <CardHeader><CardTitle className="text-lg">📊 提交统计</CardTitle></CardHeader>
          <CardContent><div className="flex gap-4 flex-wrap">{stats.map(s => (<div key={s.title} className="text-center px-4 py-2 bg-gray-50 rounded-lg"><div className="text-sm font-medium">{s.title}</div><div className="text-lg font-bold text-blue-600">{s.submitted}/{s.total}</div>{isAdmin && s.submitted > 0 && <Button variant="ghost" size="sm" className="text-xs p-0 h-auto mt-1" onClick={() => handleBatchDownload(s.title)}><FolderDown className="w-3 h-3 mr-1" />打包下载</Button>}</div>))}</div></CardContent>
        </Card>
        <div className="grid lg:grid-cols-3 gap-6">
          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2">{isAdmin ? <Settings className="w-5 h-5 text-purple-600"/> : <Upload className="w-5 h-5 text-blue-600"/>}{isAdmin ? '管理员面板' : '提交作业'}</CardTitle></CardHeader>
            <CardContent>
              {isAdmin ? (
                <div className="space-y-4"><div><Label>按作业筛选</Label><select value={adminFilter} onChange={e => setAdminFilter(e.target.value)} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm shadow-sm focus:outline-none focus:ring-2 focus:ring-purple-500"><option value="">全部作业</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div><div className="text-sm text-gray-600">共 <strong>{filteredList.length}</strong> 条提交记录</div><div className="border rounded-lg max-h-[400px] overflow-y-auto">{filteredList.length === 0 ? <div className="text-center py-8 text-gray-500">暂无记录</div> : <div className="divide-y">{filteredList.map(s => (<div key={s.id} className="p-3 hover:bg-gray-50 flex justify-between items-center"><div><div className="font-medium text-sm">{s.studentName}</div><div className="text-xs text-gray-500">{s.homeworkTitle} · {s.fileName}</div></div><div className="flex items-center gap-2">{s.score !== undefined && <Badge variant="secondary">{s.score}分</Badge>}<Button variant="outline" size="sm" onClick={() => handleDownload(s.filePath, s.fileName)}><Download className="w-4 h-4" /></Button></div></div>))}</div>}</div></div>
              ) : user ? (
                <form onSubmit={submit} className="space-y-4">
                  <div className="grid grid-cols-2 gap-4"><div><Label>姓名</Label><Input value={user.name} readOnly className="bg-gray-50"/></div><div><Label>学号</Label><Input value={user.id} readOnly className="bg-gray-50"/></div></div>
                  <div><Label>班级</Label><Input value={user.className} readOnly className="bg-gray-50"/></div>
                  <div><Label>作业次数 *</Label><select value={form.homeworkTitle} onChange={onHomeworkChange} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500" required><option value="">-- 请选择作业次数 --</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div>
                  <div><Label>说明（可选）</Label><Textarea name="description" value={form.description} onChange={onChange} rows={2}/></div>
                  <div><Label>文件 (仅 Word/PDF，≤10MB)</Label><div className="border-2 border-dashed border-gray-300 rounded-lg p-4 text-center hover:border-blue-500"><input id="fileInput" type="file" accept=".doc,.docx,.pdf" onChange={onFileChange} className="hidden"/><label htmlFor="fileInput" className="cursor-pointer"><Upload className="w-8 h-8 mx-auto text-gray-400 mb-1"/><p className="text-sm text-gray-600">点击选择文件</p></label></div>{file && <div className="flex items-center gap-2 p-2 bg-blue-50 rounded-lg mt-2"><FileText className="w-4 h-4 text-blue-600"/><span className="flex-1 text-sm truncate">{file.name}</span><Button type="button" variant="ghost" size="sm" onClick={() => setFile(null)}>✕</Button></div>}</div>
                  {msg && <Alert><AlertDescription className="flex items-center gap-2">{msg.type === 'success' && <CheckCircle2 className="w-4 h-4 text-green-600"/>}{msg.text}</AlertDescription></Alert>}
                  <div className="flex gap-2"><Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={loading}>{loading ? '提交中...' : '提交作业'}</Button><Button type="button" variant="outline" onClick={() => setShowPasswordDialog(true)}><KeyRound className="w-4 h-4" /></Button></div>
                </form>
              ) : (
                <div className="text-center py-12 text-gray-500"><Upload className="w-12 h-12 mx-auto mb-3 opacity-30"/><p className="mb-4">请登录后提交作业</p><Button onClick={() => { setLoginType('student'); setShowLogin(true); }}><LogIn className="w-4 h-4 mr-2"/>学生登录</Button><div className="mt-4"><Button variant="outline" onClick={() => { setLoginType('admin'); setShowLogin(true); }}><Settings className="w-4 h-4 mr-2"/>管理员登录</Button></div></div>
              )}
            </CardContent>
          </Card>
          <Card className="shadow-xl">
            <CardHeader>
              <CardTitle className="flex items-center gap-2"><Clock className="w-5 h-5 text-purple-600"/>提交状态</CardTitle>
              {isAdmin && <CardDescription className="text-xs">点击已提交的格子可录入分数</CardDescription>}
            </CardHeader>
            <CardContent>
              <div className="flex items-center mb-3 pl-2"><div className="w-16 text-sm font-medium">姓名</div><div className="flex gap-1">{HOMEWORK_LIST.map((_, i) => (<div key={i} className="w-5 text-center text-xs text-gray-500">{i + 1}</div>))}</div></div>
              <div className="space-y-2 max-h-[500px] overflow-y-auto">{STUDENTS.map(student => (<div key={student.id} className={`flex items-center p-2 rounded-lg ${user && student.id === user.id ? 'bg-blue-50 border border-blue-200' : 'hover:bg-gray-50'}`}><div className="w-16 text-sm font-medium truncate">{student.name}</div><div className="flex gap-1">{HOMEWORK_LIST.map(hw => (<StatusCell key={hw} submitted={getStudentStatus(student.name, hw)} score={getStudentScore(student.name, hw)} isAdmin={isAdmin} onEditScore={() => openScoreDialog(student.name, hw)} />))}</div></div>))}</div>
              <div className="flex items-center gap-4 mt-4 pt-4 border-t text-sm flex-wrap">
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-green-500"/> ≥80分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-yellow-500"/> 60-79分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-orange-500"/> &lt;60分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-gray-400"/> 未评分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-red-400"/> 未提交</div>
              </div>
            </CardContent>
          </Card>
          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2"><FileText className="w-5 h-5 text-green-600"/>最近提交</CardTitle></CardHeader>
            <CardContent>
              {list.length === 0 ? (<div className="text-center py-12 text-gray-500"><FileText className="w-12 h-12 mx-auto mb-3 opacity-30"/><p>暂无记录</p></div>) : (<div className="space-y-2 max-h-[500px] overflow-y-auto">{list.map(s => (<div key={s.id} className={`p-3 border rounded-lg bg-white hover:shadow-sm ${user && s.studentId === user.id ? 'border-blue-200 bg-blue-50' : ''}`}><div className="flex justify-between items-start mb-1"><span className="font-medium text-sm">{s.studentName}</span><div className="flex items-center gap-2"><Badge variant="secondary" className="text-xs">{s.homeworkTitle}</Badge>{s.score !== undefined && <Badge className="bg-yellow-500 text-white text-xs">{s.score}分</Badge>}{isAdmin && <Button variant="ghost" size="sm" className="h-6 w-6 p-0" onClick={() => handleDownload(s.filePath, s.fileName)}><Download className="w-3 h-3" /></Button>}</div></div><div className="text-xs text-gray-500">{s.fileName}</div><div className="text-xs text-gray-400 mt-1">{new Date(s.submittedAt).toLocaleString('zh-CN')}</div></div>))}</div>)}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
ENDOFFILE

# 3. 重新构建
cd /home/ubuntu
pnpm run build
# 4. 重启服务
pm2 restart homework-v2
# 5. 检查
sleep 3
ss -tuln | grep 3001
# 更新评分API
cat > /home/ubuntu/src/app/api/score/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { readFile, writeFile, mkdir } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';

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

async function saveSubmissions(data: any[]) {
  await mkdir(path.dirname(DATA_FILE), { recursive: true });
  await writeFile(DATA_FILE, JSON.stringify(data, null, 2));
}

// 获取分数
export async function GET(request: NextRequest) {
  try {
    const { searchParams } = new URL(request.url);
    const studentName = searchParams.get('studentName');
    const homeworkTitle = searchParams.get('homeworkTitle');
    
    const submissions = await getSubmissions();
    
    if (studentName && homeworkTitle) {
      const submission = submissions.find(
        s => s.studentName === studentName && s.homeworkTitle === homeworkTitle
      );
      return NextResponse.json({ 
        grade: submission?.grade || null,
        bonus: submission?.bonus || 0,
        score: submission?.score || null
      });
    }
    
    // 返回所有分数
    const scores: Record<string, Record<string, any>> = {};
    for (const s of submissions) {
      if (!scores[s.studentName]) scores[s.studentName] = {};
      if (s.score !== undefined) {
        scores[s.studentName][s.homeworkTitle] = {
          grade: s.grade,
          bonus: s.bonus || 0,
          score: s.score
        };
      }
    }
    
    return NextResponse.json({ scores });
  } catch {
    return NextResponse.json({ error: '获取分数失败' }, { status: 500 });
  }
}

// 设置分数（管理员）
export async function POST(request: NextRequest) {
  try {
    const { studentName, homeworkTitle, grade, bonus } = await request.json();
    
    if (!studentName || !homeworkTitle || !grade) {
      return NextResponse.json({ error: '参数不完整' }, { status: 400 });
    }
    
    const gradeScores: Record<string, number> = {
      'A': 12.5,
      'B': 11,
      'C': 9.5,
      'D': 8
    };
    
    const baseScore = gradeScores[grade] || 0;
    const bonusScore = Number(bonus) || 0;
    const totalScore = baseScore + bonusScore;
    
    const submissions = await getSubmissions();
    const index = submissions.findIndex(
      s => s.studentName === studentName && s.homeworkTitle === homeworkTitle
    );
    
    if (index === -1) {
      return NextResponse.json({ error: '提交记录不存在' }, { status: 404 });
    }
    
    submissions[index].grade = grade;
    submissions[index].bonus = bonusScore;
    submissions[index].score = totalScore;
    await saveSubmissions(submissions);
    
    return NextResponse.json({ 
      success: true, 
      message: '评分成功',
      score: totalScore
    });
  } catch {
    return NextResponse.json({ error: '保存分数失败' }, { status: 500 });
  }
}
EOF

# 更新主页面
cat > /home/ubuntu/src/app/page.tsx << 'ENDOFFILE'
'use client';
import { useState, useEffect } from 'react';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Textarea } from '@/components/ui/textarea';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Badge } from '@/components/ui/badge';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from '@/components/ui/dialog';
import { Upload, FileText, CheckCircle2, Clock, LogOut, LogIn, Download, Settings, FolderDown, KeyRound, Star, Trophy } from 'lucide-react';

const STUDENTS = [
  { name: '韩炳凡', id: '202240608136', className: '23大数据' },
  { name: '伊文金', id: '202340408101', className: '23大数据' },
  { name: '赵旭阳', id: '202340408102', className: '23大数据' },
  { name: '巨年曜', id: '202340408103', className: '23大数据' },
  { name: '陈永庆', id: '202340408104', className: '23大数据' },
  { name: '胡承润', id: '202340408105', className: '23大数据' },
  { name: '马雲翔', id: '202340408106', className: '23大数据' },
  { name: '方若', id: '202340408107', className: '23大数据' },
  { name: '王强', id: '202340408108', className: '23大数据' },
  { name: '李士煜', id: '202340408109', className: '23大数据' },
  { name: '厉国祎', id: '202340408110', className: '23大数据' },
  { name: '罗宇诚', id: '202340408111', className: '23大数据' },
  { name: '赵志康', id: '202340408112', className: '23大数据' },
  { name: '雷凌峰', id: '202340408113', className: '23大数据' },
  { name: '黄诗海', id: '202340408114', className: '23大数据' },
  { name: '高静怡', id: '202340408115', className: '23大数据' },
  { name: '廖紫豪', id: '202340408116', className: '23大数据' },
  { name: '刘宇溪', id: '202340408117', className: '23大数据' },
  { name: '何思炎', id: '202340408118', className: '23大数据' },
  { name: '余训俊', id: '202340408119', className: '23大数据' },
  { name: '徐梦洁', id: '202340408120', className: '23大数据' },
  { name: '陈一帆', id: '202340408122', className: '23大数据' },
  { name: '谈文昊', id: '202340408124', className: '23大数据' },
  { name: '胡航', id: '202340408125', className: '23大数据' },
  { name: '祝心怡', id: '202340408126', className: '23大数据' },
  { name: '何章越', id: '202340408127', className: '23大数据' },
  { name: '胡倩', id: '202340408128', className: '23大数据' },
  { name: '任天石', id: '202340408129', className: '23大数据' },
  { name: '程宇贤', id: '202340408130', className: '23大数据' },
  { name: '段锐航', id: '202340408131', className: '23大数据' },
  { name: '万伟', id: '202340408132', className: '23大数据' },
  { name: '段辉杨', id: '202340408133', className: '23大数据' },
  { name: '陈雪莲', id: '202340408134', className: '23大数据' },
  { name: '陈叙言', id: '202340408135', className: '23大数据' },
  { name: '邓春燕', id: '202340408136', className: '23大数据' },
  { name: '陈叶', id: '202340408137', className: '23大数据' },
  { name: '候睿琦', id: '202340408138', className: '23大数据' },
  { name: '刘锦刚', id: '202340408139', className: '23大数据' },
  { name: '葛雨彤', id: '202340408140', className: '23大数据' },
  { name: '王强', id: '202340408141', className: '23大数据' },
  { name: '彭华建', id: '202340408142', className: '23大数据' },
  { name: '舒浩天', id: '202340408143', className: '23大数据' },
  { name: '吴新宇', id: '202340408144', className: '23大数据' },
  { name: '陈果', id: '202340408145', className: '23大数据' },
  { name: '魏志成', id: '202340408146', className: '23大数据' },
  { name: '童荣林', id: '202340408147', className: '23大数据' },
  { name: '陈星昭', id: '202340408148', className: '23大数据' },
  { name: '杨家乐', id: '202340408149', className: '23大数据' },
  { name: '吴欣雨', id: '202340408150', className: '23大数据' },
  { name: '龚宇鑫', id: '202340506342', className: '23大数据' },
  { name: '卢锦雪', id: '202341102144', className: '23大数据' },
];

const HOMEWORK_LIST = ['第1次作业', '第2次作业', '第3次作业', '第4次作业', '第5次作业', '第6次作业', '第7次作业', '第8次作业'];
const MAX_FILE_SIZE = 10 * 1024 * 1024;

const GRADE_SCORES: Record<string, number> = { 'A': 12.5, 'B': 11, 'C': 9.5, 'D': 8 };
const GRADE_COLORS: Record<string, string> = { 'A': 'bg-green-500', 'B': 'bg-blue-500', 'C': 'bg-yellow-500', 'D': 'bg-orange-500' };

interface Submission { 
  id: string; studentName: string; studentId: string; className: string; 
  homeworkTitle: string; description: string; fileName: string; filePath: string; 
  submittedAt: string; grade?: string; bonus?: number; score?: number; 
}
interface User { name: string; id: string; className: string; }
interface ScoreInfo { grade: string; bonus: number; score: number; }

function StatusCell({ submitted, scoreInfo, isAdmin, onEditScore }: { 
  submitted: boolean; scoreInfo?: ScoreInfo; isAdmin: boolean; onEditScore?: () => void 
}) {
  if (!submitted) return <div className="w-7 h-7 rounded-full bg-red-400 flex items-center justify-center" title="未提交"><span className="text-white text-xs">-</span></div>;
  
  if (!scoreInfo) return (
    <div 
      className={`w-7 h-7 rounded-full bg-gray-400 flex items-center justify-center cursor-${isAdmin ? 'pointer' : 'default'} hover:opacity-80`}
      title="已提交，未评分"
      onClick={isAdmin && onEditScore ? onEditScore : undefined}
    >
      <span className="text-white text-xs">?</span>
    </div>
  );
  
  return (
    <div 
      className={`w-7 h-7 rounded-full ${GRADE_COLORS[scoreInfo.grade] || 'bg-gray-400'} flex items-center justify-center cursor-${isAdmin ? 'pointer' : 'default'} hover:opacity-80 relative`}
      title={`${scoreInfo.grade} = ${GRADE_SCORES[scoreInfo.grade]}分${scoreInfo.bonus > 0 ? ` + ${scoreInfo.bonus}分奖励` : ''} = ${scoreInfo.score}分`}
      onClick={isAdmin && onEditScore ? onEditScore : undefined}
    >
      <span className="text-white text-xs font-bold">{scoreInfo.grade}</span>
      {scoreInfo.bonus > 0 && (
        <div className="absolute -top-1 -right-1 w-3 h-3 bg-yellow-400 rounded-full flex items-center justify-center">
          <span className="text-[6px] text-black font-bold">+</span>
        </div>
      )}
    </div>
  );
}

export default function Page() {
  const [user, setUser] = useState<User | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [showLogin, setShowLogin] = useState(false);
  const [loginType, setLoginType] = useState<'student' | 'admin'>('student');
  const [loginForm, setLoginForm] = useState({ studentId: '', password: '' });
  const [loginLoading, setLoginLoading] = useState(false);
  const [loginError, setLoginError] = useState('');
  const [form, setForm] = useState({ homeworkTitle: '', description: '' });
  const [file, setFile] = useState<File | null>(null);
  const [loading, setLoading] = useState(false);
  const [msg, setMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [list, setList] = useState<Submission[]>([]);
  const [scores, setScores] = useState<Record<string, Record<string, ScoreInfo>>>({});
  const [adminFilter, setAdminFilter] = useState('');
  const [showPasswordDialog, setShowPasswordDialog] = useState(false);
  const [passwordForm, setPasswordForm] = useState({ oldPassword: '', newPassword: '', confirmPassword: '' });
  const [passwordLoading, setPasswordLoading] = useState(false);
  const [passwordMsg, setPasswordMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [isFirstLogin, setIsFirstLogin] = useState(false);
  const [showScoreDialog, setShowScoreDialog] = useState(false);
  const [editingScore, setEditingScore] = useState({ studentName: '', homeworkTitle: '', grade: 'A', bonus: '0' });

  useEffect(() => {
    const savedUser = localStorage.getItem('homework_user');
    const savedIsAdmin = localStorage.getItem('homework_is_admin');
    if (savedUser) setUser(JSON.parse(savedUser));
    if (savedIsAdmin === 'true') setIsAdmin(true);
    fetchList();
  }, []);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoginLoading(true);
    setLoginError('');
    try {
      const endpoint = loginType === 'admin' ? '/api/admin/login' : '/api/login';
      const res = await fetch(endpoint, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(loginForm) });
      const data = await res.json();
      if (res.ok) {
        if (loginType === 'admin') { setIsAdmin(true); localStorage.setItem('homework_is_admin', 'true'); setShowLogin(false); }
        else { setUser(data.student); localStorage.setItem('homework_user', JSON.stringify(data.student)); if (data.isFirstLogin) { setIsFirstLogin(true); setShowPasswordDialog(true); } setShowLogin(false); }
        setLoginForm({ studentId: '', password: '' });
      } else { setLoginError(data.error); }
    } catch { setLoginError('网络错误'); }
    setLoginLoading(false);
  };

  const handleLogout = () => { setUser(null); setIsAdmin(false); setIsFirstLogin(false); localStorage.removeItem('homework_user'); localStorage.removeItem('homework_is_admin'); setForm({ homeworkTitle: '', description: '' }); setFile(null); setMsg(null); };

  const handleChangePassword = async (e: React.FormEvent) => {
    e.preventDefault();
    if (passwordForm.newPassword !== passwordForm.confirmPassword) { setPasswordMsg({ type: 'error', text: '两次密码不一致' }); return; }
    if (passwordForm.newPassword.length < 6) { setPasswordMsg({ type: 'error', text: '密码至少6位' }); return; }
    setPasswordLoading(true);
    try {
      const res = await fetch('/api/change-password', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ studentId: user?.id, oldPassword: passwordForm.oldPassword, newPassword: passwordForm.newPassword }) });
      const data = await res.json();
      if (res.ok) { setPasswordMsg({ type: 'success', text: '密码修改成功' }); setTimeout(() => { setShowPasswordDialog(false); setIsFirstLogin(false); setPasswordForm({ oldPassword: '', newPassword: '', confirmPassword: '' }); setPasswordMsg(null); }, 1500); }
      else { setPasswordMsg({ type: 'error', text: data.error }); }
    } catch { setPasswordMsg({ type: 'error', text: '网络错误' }); }
    setPasswordLoading(false);
  };

  const onHomeworkChange = (e: React.ChangeEvent<HTMLSelectElement>) => { setForm(prev => ({ ...prev, homeworkTitle: e.target.value })); setMsg(null); };
  const onChange = (e: React.ChangeEvent<HTMLTextAreaElement>) => setForm(p => ({ ...p, [e.target.name]: e.target.value }));
  const onFileChange = (e: React.ChangeEvent<HTMLInputElement>) => { const f = e.target.files?.[0]; if (f?.size && f.size > MAX_FILE_SIZE) return setMsg({ type: 'error', text: '文件不能超过10MB' }); setFile(f || null); setMsg(null); };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return setMsg({ type: 'error', text: '请先登录' });
    if (!file || !form.homeworkTitle) return setMsg({ type: 'error', text: '请选择作业次数并上传文件' });
    setLoading(true);
    try {
      const fd = new FormData();
      fd.append('studentName', user.name); fd.append('studentId', user.id); fd.append('className', user.className);
      fd.append('homeworkTitle', form.homeworkTitle); fd.append('description', form.description); fd.append('file', file);
      const r = await fetch('/api/submit', { method: 'POST', body: fd });
      const d = await r.json();
      if (r.ok) { setMsg({ type: 'success', text: d.message }); setForm({ homeworkTitle: '', description: '' }); setFile(null); fetchList(); }
      else setMsg({ type: 'error', text: d.error });
    } catch { setMsg({ type: 'error', text: '网络错误' }); }
    setLoading(false);
  };

  const fetchList = async () => {
    try {
      const r = await fetch('/api/submissions');
      const d = await r.json();
      if (r.ok) {
        setList(d.submissions || []);
        const scoresData: Record<string, Record<string, ScoreInfo>> = {};
        for (const s of d.submissions || []) {
          if (!scoresData[s.studentName]) scoresData[s.studentName] = {};
          if (s.grade) scoresData[s.studentName][s.homeworkTitle] = { grade: s.grade, bonus: s.bonus || 0, score: s.score };
        }
        setScores(scoresData);
      }
    } catch {}
  };

  const getStudentStatus = (studentName: string, homeworkTitle: string) => list.some(s => s.studentName === studentName && s.homeworkTitle === homeworkTitle);
  const getStudentScore = (studentName: string, homeworkTitle: string) => scores[studentName]?.[homeworkTitle];
  
  const getTotalScore = (studentName: string) => {
    const studentScores = scores[studentName];
    if (!studentScores) return 0;
    return Object.values(studentScores).reduce((sum, s) => sum + (s?.score || 0), 0);
  };

  const stats = HOMEWORK_LIST.map(hw => ({ title: hw, submitted: list.filter(s => s.homeworkTitle === hw).length, total: STUDENTS.length }));

  const handleDownload = async (filePath: string, fileName: string) => {
    try { const response = await fetch(`/api/download/${encodeURIComponent(filePath)}`); if (!response.ok) { alert('文件下载失败'); return; } const blob = await response.blob(); const url = window.URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = fileName; document.body.appendChild(a); a.click(); document.body.removeChild(a); window.URL.revokeObjectURL(url); } catch { alert('下载失败'); }
  };

  const handleBatchDownload = async (homeworkTitle: string) => {
    try { const response = await fetch(`/api/batch-download/${encodeURIComponent(homeworkTitle)}`); if (!response.ok) { alert('批量下载失败'); return; } const blob = await response.blob(); const url = window.URL.createObjectURL(blob); const a = document.createElement('a'); a.href = url; a.download = `${homeworkTitle}.zip`; document.body.appendChild(a); a.click(); document.body.removeChild(a); window.URL.revokeObjectURL(url); } catch { alert('批量下载失败'); }
  };

  const openScoreDialog = (studentName: string, homeworkTitle: string) => {
    const currentScore = getStudentScore(studentName, homeworkTitle);
    setEditingScore({ 
      studentName, 
      homeworkTitle, 
      grade: currentScore?.grade || 'A', 
      bonus: String(currentScore?.bonus || 0) 
    });
    setShowScoreDialog(true);
  };

  const handleSaveScore = async () => {
    const bonus = parseFloat(editingScore.bonus) || 0;
    if (bonus < 0) {
      alert('额外加分不能为负数');
      return;
    }
    try {
      const res = await fetch('/api/score', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          studentName: editingScore.studentName,
          homeworkTitle: editingScore.homeworkTitle,
          grade: editingScore.grade,
          bonus: bonus
        })
      });
      if (res.ok) {
        setShowScoreDialog(false);
        fetchList();
      } else {
        alert('保存失败');
      }
    } catch {
      alert('网络错误');
    }
  };

  const filteredList = adminFilter ? list.filter(s => s.homeworkTitle === adminFilter) : list;

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-purple-50 p-4">
      <div className="max-w-7xl mx-auto py-8">
        <div className="flex justify-between items-center mb-6">
          <h1 className="text-3xl font-bold text-transparent bg-clip-text bg-gradient-to-r from-blue-600 to-purple-600">23大数据 作业提交系统 v2</h1>
          <div className="flex items-center gap-4">
            {isAdmin && <Badge className="bg-purple-600 text-white px-3 py-1">管理员</Badge>}
            {user && <><span className="text-sm">欢迎，<strong>{user.name}</strong> ({user.id})</span><Button variant="outline" size="sm" onClick={() => { setUser(null); localStorage.removeItem('homework_user'); }}><LogOut className="w-4 h-4 mr-1"/>退出学生登录</Button></>}
            <Button variant="outline" size="sm" onClick={handleLogout}><LogOut className="w-4 h-4 mr-1"/>退出</Button>
          </div>
        </div>
        {showLogin && (
          <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
            <Card className="w-full max-w-md shadow-xl">
              <CardHeader><CardTitle>{loginType === 'admin' ? '管理员登录' : '学生登录'}</CardTitle><CardDescription>{loginType === 'admin' ? '请输入管理员账号密码' : '请输入学号和密码登录'}</CardDescription></CardHeader>
              <CardContent>
                <div className="flex gap-2 mb-4"><Button variant={loginType === 'student' ? 'default' : 'outline'} className="flex-1" onClick={() => setLoginType('student')}>学生登录</Button><Button variant={loginType === 'admin' ? 'default' : 'outline'} className="flex-1" onClick={() => setLoginType('admin')}>管理员登录</Button></div>
                <form onSubmit={handleLogin} className="space-y-4">
                  <div><Label>{loginType === 'admin' ? '管理员账号' : '学号'}</Label><Input value={loginForm.studentId} onChange={e => setLoginForm(prev => ({ ...prev, studentId: e.target.value }))} placeholder={loginType === 'admin' ? '请输入管理员账号' : '请输入学号'} required /></div>
                  <div><Label>密码</Label><Input type="password" value={loginForm.password} onChange={e => setLoginForm(prev => ({ ...prev, password: e.target.value }))} placeholder={loginType === 'admin' ? '请输入管理员密码' : '默认密码为学号后6位'} required /></div>
                  {loginError && <Alert variant="destructive"><AlertDescription>{loginError}</AlertDescription></Alert>}
                  <div className="flex gap-2"><Button type="button" variant="outline" className="flex-1" onClick={() => { setShowLogin(false); setLoginError(''); }}>取消</Button><Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={loginLoading}>{loginLoading ? '登录中...' : '登录'}</Button></div>
                </form>
              </CardContent>
            </Card>
          </div>
        )}
        <Dialog open={showPasswordDialog} onOpenChange={setShowPasswordDialog}>
          <DialogContent>
            <DialogHeader><DialogTitle className="flex items-center gap-2"><KeyRound className="w-5 h-5" />{isFirstLogin ? '首次登录，请修改密码' : '修改密码'}</DialogTitle><DialogDescription>{isFirstLogin ? '为了账户安全，请修改默认密码' : '请输入原密码和新密码'}</DialogDescription></DialogHeader>
            <form onSubmit={handleChangePassword} className="space-y-4">
              <div><Label>原密码</Label><Input type="password" value={passwordForm.oldPassword} onChange={e => setPasswordForm(prev => ({ ...prev, oldPassword: e.target.value }))} placeholder="请输入原密码" required /></div>
              <div><Label>新密码</Label><Input type="password" value={passwordForm.newPassword} onChange={e => setPasswordForm(prev => ({ ...prev, newPassword: e.target.value }))} placeholder="请输入新密码（至少6位）" required /></div>
              <div><Label>确认新密码</Label><Input type="password" value={passwordForm.confirmPassword} onChange={e => setPasswordForm(prev => ({ ...prev, confirmPassword: e.target.value }))} placeholder="请再次输入新密码" required /></div>
              {passwordMsg && <Alert variant={passwordMsg.type === 'error' ? 'destructive' : 'default'}><AlertDescription>{passwordMsg.text}</AlertDescription></Alert>}
              <div className="flex gap-2">{!isFirstLogin && <Button type="button" variant="outline" className="flex-1" onClick={() => setShowPasswordDialog(false)}>取消</Button>}<Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={passwordLoading}>{passwordLoading ? '修改中...' : '确认修改'}</Button></div>
            </form>
          </DialogContent>
        </Dialog>
        <Dialog open={showScoreDialog} onOpenChange={setShowScoreDialog}>
          <DialogContent>
            <DialogHeader>
              <DialogTitle className="flex items-center gap-2"><Star className="w-5 h-5 text-yellow-500" />评分</DialogTitle>
              <DialogDescription>学生：{editingScore.studentName} | 作业：{editingScore.homeworkTitle}</DialogDescription>
            </DialogHeader>
            <div className="space-y-4">
              <div>
                <Label>等级</Label>
                <div className="flex gap-2 mt-2">
                  {['A', 'B', 'C', 'D'].map(g => (
                    <Button
                      key={g}
                      type="button"
                      variant={editingScore.grade === g ? 'default' : 'outline'}
                      className={`flex-1 ${editingScore.grade === g ? GRADE_COLORS[g] + ' text-white' : ''}`}
                      onClick={() => setEditingScore(prev => ({ ...prev, grade: g }))}
                    >
                      <div className="text-center">
                        <div className="font-bold">{g}</div>
                        <div className="text-xs opacity-80">{GRADE_SCORES[g]}分</div>
                      </div>
                    </Button>
                  ))}
                </div>
              </div>
              <div>
                <Label>额外加分（优秀作业奖励，默认0）</Label>
                <Input 
                  type="number" 
                  min="0" 
                  step="0.5"
                  value={editingScore.bonus} 
                  onChange={e => setEditingScore(prev => ({ ...prev, bonus: e.target.value }))} 
                  placeholder="0" 
                />
              </div>
              <div className="p-3 bg-blue-50 rounded-lg">
                <div className="text-sm text-gray-600">本次得分：</div>
                <div className="text-2xl font-bold text-blue-600">
                  {(GRADE_SCORES[editingScore.grade] || 0) + (parseFloat(editingScore.bonus) || 0)} 分
                </div>
                <div className="text-xs text-gray-500">
                  = {GRADE_SCORES[editingScore.grade]}（{editingScore.grade}级）+ {parseFloat(editingScore.bonus) || 0}（奖励）
                </div>
              </div>
              <div className="flex gap-2">
                <Button variant="outline" className="flex-1" onClick={() => setShowScoreDialog(false)}>取消</Button>
                <Button className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" onClick={handleSaveScore}>保存</Button>
              </div>
            </div>
          </DialogContent>
        </Dialog>
        <Card className="shadow-xl mb-6">
          <CardHeader><CardTitle className="text-lg">📊 提交统计（满分100分 = 8次作业 × 12.5分）</CardTitle></CardHeader>
          <CardContent>
            <div className="flex gap-4 flex-wrap">{stats.map(s => (<div key={s.title} className="text-center px-4 py-2 bg-gray-50 rounded-lg"><div className="text-sm font-medium">{s.title}</div><div className="text-lg font-bold text-blue-600">{s.submitted}/{s.total}</div>{isAdmin && s.submitted > 0 && <Button variant="ghost" size="sm" className="text-xs p-0 h-auto mt-1" onClick={() => handleBatchDownload(s.title)}><FolderDown className="w-3 h-3 mr-1" />打包下载</Button>}</div>))}</div>
          </CardContent>
        </Card>
        <div className="grid lg:grid-cols-3 gap-6">
          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2">{isAdmin ? <Settings className="w-5 h-5 text-purple-600"/> : <Upload className="w-5 h-5 text-blue-600"/>}{isAdmin ? '管理员面板' : '提交作业'}</CardTitle></CardHeader>
            <CardContent>
              {isAdmin ? (
                <div className="space-y-4">
                  <div><Label>按作业筛选</Label><select value={adminFilter} onChange={e => setAdminFilter(e.target.value)} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm shadow-sm focus:outline-none focus:ring-2 focus:ring-purple-500"><option value="">全部作业</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div>
                  <div className="text-sm text-gray-600">共 <strong>{filteredList.length}</strong> 条提交记录</div>
                  <div className="border rounded-lg max-h-[400px] overflow-y-auto">{filteredList.length === 0 ? <div className="text-center py-8 text-gray-500">暂无记录</div> : <div className="divide-y">{filteredList.map(s => (<div key={s.id} className="p-3 hover:bg-gray-50 flex justify-between items-center"><div><div className="font-medium text-sm">{s.studentName}</div><div className="text-xs text-gray-500">{s.homeworkTitle} · {s.fileName}</div></div><div className="flex items-center gap-2">{s.grade && <Badge className={`${GRADE_COLORS[s.grade]} text-white`}>{s.grade}{s.bonus > 0 && <span className="ml-1">+{s.bonus}</span>}</Badge>}<Button variant="outline" size="sm" onClick={() => handleDownload(s.filePath, s.fileName)}><Download className="w-4 h-4" /></Button></div></div>))}</div>}</div>
                </div>
              ) : user ? (
                <form onSubmit={submit} className="space-y-4">
                  <div className="grid grid-cols-2 gap-4"><div><Label>姓名</Label><Input value={user.name} readOnly className="bg-gray-50"/></div><div><Label>学号</Label><Input value={user.id} readOnly className="bg-gray-50"/></div></div>
                  <div><Label>班级</Label><Input value={user.className} readOnly className="bg-gray-50"/></div>
                  <div><Label>作业次数 *</Label><select value={form.homeworkTitle} onChange={onHomeworkChange} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm shadow-sm focus:outline-none focus:ring-2 focus:ring-blue-500" required><option value="">-- 请选择作业次数 --</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div>
                  <div><Label>说明（可选）</Label><Textarea name="description" value={form.description} onChange={onChange} rows={2}/></div>
                  <div><Label>文件 (仅 Word/PDF，≤10MB)</Label><div className="border-2 border-dashed border-gray-300 rounded-lg p-4 text-center hover:border-blue-500"><input id="fileInput" type="file" accept=".doc,.docx,.pdf" onChange={onFileChange} className="hidden"/><label htmlFor="fileInput" className="cursor-pointer"><Upload className="w-8 h-8 mx-auto text-gray-400 mb-1"/><p className="text-sm text-gray-600">点击选择文件</p></label></div>{file && <div className="flex items-center gap-2 p-2 bg-blue-50 rounded-lg mt-2"><FileText className="w-4 h-4 text-blue-600"/><span className="flex-1 text-sm truncate">{file.name}</span><Button type="button" variant="ghost" size="sm" onClick={() => setFile(null)}>✕</Button></div>}</div>
                  {msg && <Alert><AlertDescription className="flex items-center gap-2">{msg.type === 'success' && <CheckCircle2 className="w-4 h-4 text-green-600"/>}{msg.text}</AlertDescription></Alert>}
                  <div className="flex gap-2"><Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={loading}>{loading ? '提交中...' : '提交作业'}</Button><Button type="button" variant="outline" onClick={() => setShowPasswordDialog(true)}><KeyRound className="w-4 h-4" /></Button></div>
                </form>
              ) : (
                <div className="text-center py-12 text-gray-500"><Upload className="w-12 h-12 mx-auto mb-3 opacity-30"/><p className="mb-4">请登录后提交作业</p><Button onClick={() => { setLoginType('student'); setShowLogin(true); }}><LogIn className="w-4 h-4 mr-2"/>学生登录</Button><div className="mt-4"><Button variant="outline" onClick={() => { setLoginType('admin'); setShowLogin(true); }}><Settings className="w-4 h-4 mr-2"/>管理员登录</Button></div></div>
              )}
            </CardContent>
          </Card>
          <Card className="shadow-xl">
            <CardHeader>
              <CardTitle className="flex items-center gap-2"><Trophy className="w-5 h-5 text-yellow-500"/>提交状态与成绩</CardTitle>
              {isAdmin && <CardDescription className="text-xs">点击已提交的格子可评分</CardDescription>}
            </CardHeader>
            <CardContent>
              <div className="flex items-center mb-3 pl-2">
                <div className="w-14 text-sm font-medium">姓名</div>
                <div className="flex gap-1">{HOMEWORK_LIST.map((_, i) => (<div key={i} className="w-7 text-center text-xs text-gray-500">{i + 1}</div>))}</div>
                <div className="w-12 text-center text-xs font-medium text-blue-600 ml-1">总分</div>
              </div>
              <div className="space-y-2 max-h-[450px] overflow-y-auto">
                {STUDENTS.map(student => {
                  const total = getTotalScore(student.name);
                  return (
                    <div key={student.id} className={`flex items-center p-2 rounded-lg ${user && student.id === user.id ? 'bg-blue-50 border border-blue-200' : 'hover:bg-gray-50'}`}>
                      <div className="w-14 text-sm font-medium truncate">{student.name}</div>
                      <div className="flex gap-1">
                        {HOMEWORK_LIST.map(hw => (<StatusCell key={hw} submitted={getStudentStatus(student.name, hw)} scoreInfo={getStudentScore(student.name, hw)} isAdmin={isAdmin} onEditScore={() => openScoreDialog(student.name, hw)} />))}
                      </div>
                      <div className="w-12 text-center">
                        <span className={`text-sm font-bold ${total >= 90 ? 'text-green-600' : total >= 60 ? 'text-blue-600' : 'text-gray-400'}`}>{total > 0 ? total.toFixed(1) : '-'}</span>
                      </div>
                    </div>
                  );
                })}
              </div>
              <div className="flex items-center gap-3 mt-4 pt-4 border-t text-xs flex-wrap">
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-green-500 flex items-center justify-center text-white font-bold">A</div> 12.5分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-blue-500 flex items-center justify-center text-white font-bold">B</div> 11分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-yellow-500 flex items-center justify-center text-white font-bold">C</div> 9.5分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-orange-500 flex items-center justify-center text-white font-bold">D</div> 8分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-gray-400 flex items-center justify-center text-white">?</div> 未评分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-red-400"/> 未提交</div>
              </div>
            </CardContent>
          </Card>
          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2"><FileText className="w-5 h-5 text-green-600"/>最近提交</CardTitle></CardHeader>
            <CardContent>
              {list.length === 0 ? (<div className="text-center py-12 text-gray-500"><FileText className="w-12 h-12 mx-auto mb-3 opacity-30"/><p>暂无记录</p></div>) : (<div className="space-y-2 max-h-[500px] overflow-y-auto">{list.map(s => (<div key={s.id} className={`p-3 border rounded-lg bg-white hover:shadow-sm ${user && s.studentId === user.id ? 'border-blue-200 bg-blue-50' : ''}`}><div className="flex justify-between items-start mb-1"><span className="font-medium text-sm">{s.studentName}</span><div className="flex items-center gap-2"><Badge variant="secondary" className="text-xs">{s.homeworkTitle}</Badge>{s.grade && <Badge className={`${GRADE_COLORS[s.grade]} text-white text-xs`}>{s.grade}{s.bonus > 0 && <span className="ml-1">+{s.bonus}</span>}</Badge>}{isAdmin && <Button variant="ghost" size="sm" className="h-6 w-6 p-0" onClick={() => handleDownload(s.filePath, s.fileName)}><Download className="w-3 h-3" /></Button>}</div></div><div className="text-xs text-gray-500">{s.fileName}</div><div className="text-xs text-gray-400 mt-1">{new Date(s.submittedAt).toLocaleString('zh-CN')}</div></div>))}</div>)}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
ENDOFFILE

# 重新构建
cd /home/ubuntu
pnpm run build
# 重启服务
pm2 restart homework-v2
sleep 3
echo "✅ 更新完成！"
ss -tuln | grep 3001
# 1. 首先检查项目位置
cd /home/ubuntu
ls -la
# 2. 如果 package.json 不存在，说明项目不完整，需要重新复制
# 假设原始项目在 /var/www/homework-submit
# 或者从工作目录复制
# 3. 如果有原始项目，创建完整修复脚本：
cd /home/ubuntu
# 创建必要的 API 文件
mkdir -p src/app/api/score
mkdir -p src/app/api/auto-score
# 创建 score API
cat > src/app/api/score/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { readFile, writeFile, mkdir } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';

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

async function saveSubmissions(data: any[]) {
  await mkdir(path.dirname(DATA_FILE), { recursive: true });
  await writeFile(DATA_FILE, JSON.stringify(data, null, 2));
}

const GRADE_SCORES: Record<string, number> = { 'A': 12.5, 'B': 11, 'C': 9.5, 'D': 8 };

export async function GET(request: NextRequest) {
  try {
    const submissions = await getSubmissions();
    const scores: Record<string, Record<string, any>> = {};
    for (const s of submissions) {
      if (!scores[s.studentName]) scores[s.studentName] = {};
      if (s.grade) scores[s.studentName][s.homeworkTitle] = { grade: s.grade, bonus: s.bonus || 0, score: s.score };
    }
    return NextResponse.json({ scores });
  } catch {
    return NextResponse.json({ error: '获取分数失败' }, { status: 500 });
  }
}

export async function POST(request: NextRequest) {
  try {
    const { studentName, homeworkTitle, grade, bonus } = await request.json();
    if (!studentName || !homeworkTitle || !grade) {
      return NextResponse.json({ error: '参数不完整' }, { status: 400 });
    }
    const baseScore = GRADE_SCORES[grade] || 0;
    const totalScore = baseScore + (Number(bonus) || 0);
    const submissions = await getSubmissions();
    const index = submissions.findIndex(s => s.studentName === studentName && s.homeworkTitle === homeworkTitle);
    if (index === -1) return NextResponse.json({ error: '提交记录不存在' }, { status: 404 });
    submissions[index].grade = grade;
    submissions[index].bonus = Number(bonus) || 0;
    submissions[index].score = totalScore;
    await saveSubmissions(submissions);
    return NextResponse.json({ success: true, score: totalScore });
  } catch {
    return NextResponse.json({ error: '保存分数失败' }, { status: 500 });
  }
}
EOF

# 创建 auto-score API
cat > src/app/api/auto-score/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { readFile, writeFile, mkdir } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';

const DATA_FILE = path.join(process.cwd(), 'data', 'submissions.json');
const GRADE_SCORES: Record<string, number> = { 'A': 12.5, 'B': 11, 'C': 9.5, 'D': 8 };

async function getSubmissions(): Promise<any[]> {
  try {
    if (existsSync(DATA_FILE)) {
      const data = await readFile(DATA_FILE, 'utf-8');
      return JSON.parse(data);
    }
  } catch {}
  return [];
}

async function saveSubmissions(data: any[]) {
  await mkdir(path.dirname(DATA_FILE), { recursive: true });
  await writeFile(DATA_FILE, JSON.stringify(data, null, 2));
}

export async function POST(request: NextRequest) {
  try {
    const { homeworkTitle, defaultGrade, onlyUnscored } = await request.json();
    if (!homeworkTitle || !defaultGrade) return NextResponse.json({ error: '参数不完整' }, { status: 400 });
    if (!GRADE_SCORES[defaultGrade]) return NextResponse.json({ error: '无效的等级' }, { status: 400 });
    
    const submissions = await getSubmissions();
    let updatedCount = 0;
    
    for (let i = 0; i < submissions.length; i++) {
      if (submissions[i].homeworkTitle !== homeworkTitle) continue;
      if (onlyUnscored && submissions[i].grade) continue;
      submissions[i].grade = defaultGrade;
      submissions[i].bonus = submissions[i].bonus || 0;
      submissions[i].score = GRADE_SCORES[defaultGrade] + submissions[i].bonus;
      updatedCount++;
    }
    
    if (updatedCount === 0) return NextResponse.json({ error: '没有符合条件的提交记录' }, { status: 400 });
    await saveSubmissions(submissions);
    return NextResponse.json({ success: true, message: `已为 ${updatedCount} 份作业自动评分：${defaultGrade}级`, count: updatedCount });
  } catch {
    return NextResponse.json({ error: '自动评分失败' }, { status: 500 });
  }
}
EOF

# 4. 重新构建
pnpm run build
# 5. 重启服务
pm2 restart homework-v2
# 6. 检查状态
pm2 list
ss -tuln | grep 3001
# 修复 page.tsx 中的类型错误
sed -i 's/s\.bonus > 0/(s.bonus ?? 0) > 0/g' /home/ubuntu/src/app/page.tsx
# 重新构建
cd /home/ubuntu
pnpm run build
# 重启服务
pm2 restart homework-v2
# 检查端口
ss -tuln | grep 3001
# ==================== 1. 备份旧数据 ====================
echo "📦 备份旧数据..."
cd /var/www/homework-submit
cp data/submissions.json /tmp/submissions_backup.json
cp data/passwords.json /tmp/passwords_backup.json 2>/dev/null || echo "无密码文件"
ls -la uploads/ | head -5
# ==================== 2. 停止旧版本服务 ====================
echo "🛑 停止旧版本服务..."
pm2 stop homework
pm2 delete homework
# ==================== 3. 同步数据到新版本 ====================
echo "📋 同步数据..."
# 复制提交记录
cp /tmp/submissions_backup.json /home/ubuntu/data/submissions.json
# 复制密码文件
cp /tmp/passwords_backup.json /home/ubuntu/data/passwords.json 2>/dev/null || true
# 同步上传文件
mkdir -p /home/ubuntu/uploads
cp -r /var/www/homework-submit/uploads/* /home/ubuntu/uploads/ 2>/dev/null || echo "无上传文件"
# ==================== 4. 修改新版本端口为5000 ====================
echo "🔧 修改端口配置..."
cd /home/ubuntu
# 修改 package.json
sed -i 's/"start": "next start -p 3001"/"start": "next start -p 5000"/g' package.json
sed -i 's/"start": "next start"/"start": "next start -p 5000"/g' package.json
# 如果上面没生效，强制设置
grep -q '"start"' package.json && sed -i 's|"start":.*|"start": "next start -p 5000",|' package.json
# ==================== 5. 更新 PM2 配置 ====================
echo "⚙️ 更新 PM2 配置..."
pm2 delete homework-v2
# 使用5000端口启动
pm2 start pnpm --name "homework" -- start
# 保存 PM2 配置
pm2 save
# ==================== 6. 验证 ====================
echo "✅ 验证..."
sleep 3
pm2 list
ss -tuln | grep 5000
curl -I http://localhost:5000 2>/dev/null | head -3
# ==================== 7. 检查数据 ====================
echo "📊 数据检查..."
echo "提交记录数量: $(cat /home/ubuntu/data/submissions.json | grep -c 'studentName')"
echo "上传文件数量: $(ls /home/ubuntu/uploads 2>/dev/null | wc -l)"
echo ""
echo "🎉 迁移完成！请访问 http://你的域名:5000"
# 查看服务状态
pm2 list
# 查看端口
ss -tuln | grep 5000
# 查看数据
cat /home/ubuntu/data/submissions.json | head -50
ls -la /home/ubuntu/uploads/
# 1. 检查服务状态
pm2 list
# 2. 检查端口
ss -tuln | grep -E '5000|3001'
# 3. 查看 PM2 日志
pm2 logs homework --lines 30
# 4. 检查项目目录
ls -la /home/ubuntu/
cat /home/ubuntu/package.json | grep -A2 '"start"'
# 5. 尝试手动启动看看报错
cd /home/ubuntu
pnpm start
# 1. 杀掉占用5000端口的进程
fuser -k 5000/tcp
# 2. 停止PM2
pm2 stop all
pm2 delete all
# 3. 修复 package.json（重新写入正确格式）
cat > /home/ubuntu/package.json << 'EOF'
{
  "name": "homework-submit",
  "version": "1.0.0",
  "private": true,
  "scripts": {
    "dev": "next dev -p 5000",
    "build": "next build",
    "start": "next start -p 5000"
  },
  "dependencies": {
    "@radix-ui/react-dialog": "^1.1.15",
    "class-variance-authority": "^0.7.1",
    "clsx": "^2.1.1",
    "lucide-react": "^0.483.0",
    "next": "^15.2.4",
    "react": "^19.0.0",
    "react-dom": "^19.0.0",
    "tailwind-merge": "^3.0.2"
  },
  "devDependencies": {
    "@types/node": "^22.13.13",
    "@types/react": "^19.0.12",
    "@types/react-dom": "^19.0.5",
    "autoprefixer": "^10.4.21",
    "postcss": "^8.5.3",
    "tailwindcss": "^4.0.15",
    "typescript": "^5.8.2"
  }
}
EOF

# 4. 确认文件正确
cat /home/ubuntu/package.json
# 5. 确保在正确目录启动
cd /home/ubuntu
# 6. 用PM2启动（指定工作目录）
pm2 start pnpm --name "homework" --cwd /home/ubuntu -- start
# 7. 保存PM2配置
pm2 save
# 8. 检查状态
sleep 3
pm2 list
ss -tuln | grep 5000
curl -I http://localhost:5000 | head -3
# 1. 查看项目目录结构
ls -la /home/ubuntu/
# 2. 查看数据目录
ls -la /home/ubuntu/data/
# 3. 查看上传文件目录
ls -la /home/ubuntu/uploads/
# 4. 查看提交记录
cat /home/ubuntu/data/submissions.json | head -30
# 5. 查看文件存储配置
grep -r "uploads\|DATA_FILE\|upload" /home/ubuntu/src/app/api/ 2>/dev/null | head -20
# 1. 检查下载API文件是否存在
ls -la /home/ubuntu/src/app/api/download/
# 2. 查看下载API内容
cat /home/ubuntu/src/app/api/download/[file]/route.ts 2>/dev/null || echo "文件不存在"
# 3. 检查uploads目录权限
ls -la /home/ubuntu/uploads/ | head -5
# 4. 测试下载接口
curl -I "http://localhost:5000/api/download/第2次作业_彭华建.docx" 2>/dev/null | head -10
# 查看前端下载函数
grep -A 15 "handleDownload" /home/ubuntu/src/app/page.tsx | head -20
# 在服务器上测试下载
wget -O test.docx "http://localhost:5000/api/download/第2次作业_彭华建.docx"
ls -la test.docx
# 修复前端下载函数 - 改用直接链接方式
cat > /tmp/fix_download.txt << 'EOF'
  const handleDownload = (filePath: string, fileName: string) => {
    // 直接打开链接下载，不需要fetch
    window.open(`/api/download/${encodeURIComponent(filePath)}`, '_blank');
  };

  const handleBatchDownload = (homeworkTitle: string) => {
    window.open(`/api/batch-download/${encodeURIComponent(homeworkTitle)}`, '_blank');
  };
EOF

# 备份原文件
cp /home/ubuntu/src/app/page.tsx /home/ubuntu/src/app/page.tsx.bak2
# 替换下载函数
sed -i 's/const handleDownload = async (filePath: string, fileName: string) => {.*};/const handleDownload = (filePath: string, fileName: string) => { window.open(`\/api\/download\/${encodeURIComponent(filePath)}`, "_blank"); };/g' /home/ubuntu/src/app/page.tsx
# 替换批量下载函数  
sed -i 's/const handleBatchDownload = async (homeworkTitle: string) => {.*};/const handleBatchDownload = (homeworkTitle: string) => { window.open(`\/api\/batch-download\/${encodeURIComponent(homeworkTitle)}`, "_blank"); };/g' /home/ubuntu/src/app/page.tsx
# 验证修改
grep -A2 "const handleDownload" /home/ubuntu/src/app/page.tsx | head -6
grep -A2 "const handleBatchDownload" /home/ubuntu/src/app/page.tsx | head -6
# 重新构建
cd /home/ubuntu
pnpm run build
pm2 restart homework
# 检查当前下载函数
grep "handleDownload" /home/ubuntu/src/app/page.tsx
# 检查构建状态
pm2 logs homework --lines 10 --nostream
# 直接重写 page.tsx 文件中的下载函数
# 先读取文件内容
cat /home/ubuntu/src/app/page.tsx > /tmp/page_backup.tsx
# 使用Python来替换（更可靠）
python3 << 'PYTHON_EOF'
import re

# 读取文件
with open('/home/ubuntu/src/app/page.tsx', 'r') as f:
    content = f.read()

# 替换 handleDownload 函数
old_download = r'const handleDownload = async \(filePath: string, fileName: string\) => \{[^}]+\};'
new_download = '''const handleDownload = (filePath: string, fileName: string) => {
    window.open(`/api/download/${encodeURIComponent(filePath)}`, '_blank');
  };'''
content = re.sub(old_download, new_download, content)

# 替换 handleBatchDownload 函数
old_batch = r'const handleBatchDownload = async \(homeworkTitle: string\) => \{[^}]+\};'
new_batch = '''const handleBatchDownload = (homeworkTitle: string) => {
    window.open(`/api/batch-download/${encodeURIComponent(homeworkTitle)}`, '_blank');
  };'''
content = re.sub(old_batch, new_batch, content)

# 写回文件
with open('/home/ubuntu/src/app/page.tsx', 'w') as f:
    f.write(content)

print("替换完成")
PYTHON_EOF

# 验证修改
echo "=== 修改后的下载函数 ==="
grep -A3 "const handleDownload" /home/ubuntu/src/app/page.tsx | head -5
grep -A3 "const handleBatchDownload" /home/ubuntu/src/app/page.tsx | head -5
# 重新构建
cd /home/ubuntu
pnpm run build
pm2 restart homework
# 等待启动
sleep 3
echo "=== 服务状态 ==="
pm2 list
curl -I http://localhost:5000 | head -3
# 直接覆盖写入新的 page.tsx
cat > /home/ubuntu/src/app/page.tsx << 'ENDOFFILE'
'use client';
import { useState, useEffect } from 'react';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Textarea } from '@/components/ui/textarea';
import { Alert, AlertDescription } from '@/components/ui/alert';
import { Badge } from '@/components/ui/badge';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogDescription } from '@/components/ui/dialog';
import { Upload, FileText, CheckCircle2, LogOut, LogIn, Download, Settings, FolderDown, KeyRound, Star, Trophy, Zap } from 'lucide-react';

const STUDENTS = [
  { name: '韩炳凡', id: '202240608136', className: '23大数据' },
  { name: '伊文金', id: '202340408101', className: '23大数据' },
  { name: '赵旭阳', id: '202340408102', className: '23大数据' },
  { name: '巨年曜', id: '202340408103', className: '23大数据' },
  { name: '陈永庆', id: '202340408104', className: '23大数据' },
  { name: '胡承润', id: '202340408105', className: '23大数据' },
  { name: '马雲翔', id: '202340408106', className: '23大数据' },
  { name: '方若', id: '202340408107', className: '23大数据' },
  { name: '王强', id: '202340408108', className: '23大数据' },
  { name: '李士煜', id: '202340408109', className: '23大数据' },
  { name: '厉国祎', id: '202340408110', className: '23大数据' },
  { name: '罗宇诚', id: '202340408111', className: '23大数据' },
  { name: '赵志康', id: '202340408112', className: '23大数据' },
  { name: '雷凌峰', id: '202340408113', className: '23大数据' },
  { name: '黄诗海', id: '202340408114', className: '23大数据' },
  { name: '高静怡', id: '202340408115', className: '23大数据' },
  { name: '廖紫豪', id: '202340408116', className: '23大数据' },
  { name: '刘宇溪', id: '202340408117', className: '23大数据' },
  { name: '何思炎', id: '202340408118', className: '23大数据' },
  { name: '余训俊', id: '202340408119', className: '23大数据' },
  { name: '徐梦洁', id: '202340408120', className: '23大数据' },
  { name: '陈一帆', id: '202340408122', className: '23大数据' },
  { name: '谈文昊', id: '202340408124', className: '23大数据' },
  { name: '胡航', id: '202340408125', className: '23大数据' },
  { name: '祝心怡', id: '202340408126', className: '23大数据' },
  { name: '何章越', id: '202340408127', className: '23大数据' },
  { name: '胡倩', id: '202340408128', className: '23大数据' },
  { name: '任天石', id: '202340408129', className: '23大数据' },
  { name: '程宇贤', id: '202340408130', className: '23大数据' },
  { name: '段锐航', id: '202340408131', className: '23大数据' },
  { name: '万伟', id: '202340408132', className: '23大数据' },
  { name: '段辉杨', id: '202340408133', className: '23大数据' },
  { name: '陈雪莲', id: '202340408134', className: '23大数据' },
  { name: '陈叙言', id: '202340408135', className: '23大数据' },
  { name: '邓春燕', id: '202340408136', className: '23大数据' },
  { name: '陈叶', id: '202340408137', className: '23大数据' },
  { name: '候睿琦', id: '202340408138', className: '23大数据' },
  { name: '刘锦刚', id: '202340408139', className: '23大数据' },
  { name: '葛雨彤', id: '202340408140', className: '23大数据' },
  { name: '王强', id: '202340408141', className: '23大数据' },
  { name: '彭华建', id: '202340408142', className: '23大数据' },
  { name: '舒浩天', id: '202340408143', className: '23大数据' },
  { name: '吴新宇', id: '202340408144', className: '23大数据' },
  { name: '陈果', id: '202340408145', className: '23大数据' },
  { name: '魏志成', id: '202340408146', className: '23大数据' },
  { name: '童荣林', id: '202340408147', className: '23大数据' },
  { name: '陈星昭', id: '202340408148', className: '23大数据' },
  { name: '杨家乐', id: '202340408149', className: '23大数据' },
  { name: '吴欣雨', id: '202340408150', className: '23大数据' },
  { name: '龚宇鑫', id: '202340506342', className: '23大数据' },
  { name: '卢锦雪', id: '202341102144', className: '23大数据' },
];

const HOMEWORK_LIST = ['第1次作业', '第2次作业', '第3次作业', '第4次作业', '第5次作业', '第6次作业', '第7次作业', '第8次作业'];
const MAX_FILE_SIZE = 10 * 1024 * 1024;
const GRADE_SCORES: Record<string, number> = { 'A': 12.5, 'B': 11, 'C': 9.5, 'D': 8 };
const GRADE_COLORS: Record<string, string> = { 'A': 'bg-green-500', 'B': 'bg-blue-500', 'C': 'bg-yellow-500', 'D': 'bg-orange-500' };

interface Submission { 
  id: string; studentName: string; studentId: string; className: string; 
  homeworkTitle: string; description: string; fileName: string; filePath: string; 
  submittedAt: string; grade?: string; bonus?: number; score?: number; 
}
interface User { name: string; id: string; className: string; }
interface ScoreInfo { grade: string; bonus: number; score: number; }

function StatusCell({ submitted, scoreInfo, isAdmin, onEditScore }: { 
  submitted: boolean; scoreInfo?: ScoreInfo; isAdmin: boolean; onEditScore?: () => void 
}) {
  if (!submitted) return <div className="w-7 h-7 rounded-full bg-red-400 flex items-center justify-center" title="未提交"><span className="text-white text-xs">-</span></div>;
  if (!scoreInfo) return (
    <div className={`w-7 h-7 rounded-full bg-gray-400 flex items-center justify-center ${isAdmin ? 'cursor-pointer' : ''} hover:opacity-80`} title="已提交，未评分" onClick={isAdmin && onEditScore ? onEditScore : undefined}>
      <span className="text-white text-xs">?</span>
    </div>
  );
  return (
    <div className={`w-7 h-7 rounded-full ${GRADE_COLORS[scoreInfo.grade] || 'bg-gray-400'} flex items-center justify-center ${isAdmin ? 'cursor-pointer' : ''} hover:opacity-80 relative`}
      title={`${scoreInfo.grade} = ${GRADE_SCORES[scoreInfo.grade]}分${scoreInfo.bonus > 0 ? ` + ${scoreInfo.bonus}分奖励` : ''} = ${scoreInfo.score}分`}
      onClick={isAdmin && onEditScore ? onEditScore : undefined}>
      <span className="text-white text-xs font-bold">{scoreInfo.grade}</span>
      {scoreInfo.bonus > 0 && <div className="absolute -top-1 -right-1 w-3 h-3 bg-yellow-400 rounded-full flex items-center justify-center"><span className="text-[6px] text-black font-bold">+</span></div>}
    </div>
  );
}

export default function Page() {
  const [user, setUser] = useState<User | null>(null);
  const [isAdmin, setIsAdmin] = useState(false);
  const [showLogin, setShowLogin] = useState(false);
  const [loginType, setLoginType] = useState<'student' | 'admin'>('student');
  const [loginForm, setLoginForm] = useState({ studentId: '', password: '' });
  const [loginLoading, setLoginLoading] = useState(false);
  const [loginError, setLoginError] = useState('');
  const [form, setForm] = useState({ homeworkTitle: '', description: '' });
  const [file, setFile] = useState<File | null>(null);
  const [loading, setLoading] = useState(false);
  const [msg, setMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [list, setList] = useState<Submission[]>([]);
  const [scores, setScores] = useState<Record<string, Record<string, ScoreInfo>>>({});
  const [adminFilter, setAdminFilter] = useState('');
  const [showPasswordDialog, setShowPasswordDialog] = useState(false);
  const [passwordForm, setPasswordForm] = useState({ oldPassword: '', newPassword: '', confirmPassword: '' });
  const [passwordLoading, setPasswordLoading] = useState(false);
  const [passwordMsg, setPasswordMsg] = useState<{ type: 'success' | 'error'; text: string } | null>(null);
  const [isFirstLogin, setIsFirstLogin] = useState(false);
  const [showScoreDialog, setShowScoreDialog] = useState(false);
  const [editingScore, setEditingScore] = useState({ studentName: '', homeworkTitle: '', grade: 'A', bonus: '0' });
  const [showAutoScoreDialog, setShowAutoScoreDialog] = useState(false);
  const [autoScoreForm, setAutoScoreForm] = useState({ homeworkTitle: '', defaultGrade: 'B', onlyUnscored: true });
  const [autoScoreLoading, setAutoScoreLoading] = useState(false);

  useEffect(() => {
    const savedUser = localStorage.getItem('homework_user');
    const savedIsAdmin = localStorage.getItem('homework_is_admin');
    if (savedUser) setUser(JSON.parse(savedUser));
    if (savedIsAdmin === 'true') setIsAdmin(true);
    fetchList();
  }, []);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoginLoading(true);
    setLoginError('');
    try {
      const endpoint = loginType === 'admin' ? '/api/admin/login' : '/api/login';
      const res = await fetch(endpoint, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(loginForm) });
      const data = await res.json();
      if (res.ok) {
        if (loginType === 'admin') { setIsAdmin(true); localStorage.setItem('homework_is_admin', 'true'); setShowLogin(false); }
        else { setUser(data.student); localStorage.setItem('homework_user', JSON.stringify(data.student)); if (data.isFirstLogin) { setIsFirstLogin(true); setShowPasswordDialog(true); } setShowLogin(false); }
        setLoginForm({ studentId: '', password: '' });
      } else { setLoginError(data.error); }
    } catch { setLoginError('网络错误'); }
    setLoginLoading(false);
  };

  const handleLogout = () => { setUser(null); setIsAdmin(false); setIsFirstLogin(false); localStorage.removeItem('homework_user'); localStorage.removeItem('homework_is_admin'); setForm({ homeworkTitle: '', description: '' }); setFile(null); setMsg(null); };

  const handleChangePassword = async (e: React.FormEvent) => {
    e.preventDefault();
    if (passwordForm.newPassword !== passwordForm.confirmPassword) { setPasswordMsg({ type: 'error', text: '两次密码不一致' }); return; }
    if (passwordForm.newPassword.length < 6) { setPasswordMsg({ type: 'error', text: '密码至少6位' }); return; }
    setPasswordLoading(true);
    try {
      const res = await fetch('/api/change-password', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ studentId: user?.id, oldPassword: passwordForm.oldPassword, newPassword: passwordForm.newPassword }) });
      const data = await res.json();
      if (res.ok) { setPasswordMsg({ type: 'success', text: '密码修改成功' }); setTimeout(() => { setShowPasswordDialog(false); setIsFirstLogin(false); setPasswordForm({ oldPassword: '', newPassword: '', confirmPassword: '' }); setPasswordMsg(null); }, 1500); }
      else { setPasswordMsg({ type: 'error', text: data.error }); }
    } catch { setPasswordMsg({ type: 'error', text: '网络错误' }); }
    setPasswordLoading(false);
  };

  const onHomeworkChange = (e: React.ChangeEvent<HTMLSelectElement>) => { setForm(prev => ({ ...prev, homeworkTitle: e.target.value })); setMsg(null); };
  const onChange = (e: React.ChangeEvent<HTMLTextAreaElement>) => setForm(p => ({ ...p, [e.target.name]: e.target.value }));
  const onFileChange = (e: React.ChangeEvent<HTMLInputElement>) => { const f = e.target.files?.[0]; if (f?.size && f.size > MAX_FILE_SIZE) return setMsg({ type: 'error', text: '文件不能超过10MB' }); setFile(f || null); setMsg(null); };

  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!user) return setMsg({ type: 'error', text: '请先登录' });
    if (!file || !form.homeworkTitle) return setMsg({ type: 'error', text: '请选择作业次数并上传文件' });
    setLoading(true);
    try {
      const fd = new FormData();
      fd.append('studentName', user.name); fd.append('studentId', user.id); fd.append('className', user.className);
      fd.append('homeworkTitle', form.homeworkTitle); fd.append('description', form.description); fd.append('file', file);
      const r = await fetch('/api/submit', { method: 'POST', body: fd });
      const d = await r.json();
      if (r.ok) { setMsg({ type: 'success', text: d.message }); setForm({ homeworkTitle: '', description: '' }); setFile(null); fetchList(); }
      else setMsg({ type: 'error', text: d.error });
    } catch { setMsg({ type: 'error', text: '网络错误' }); }
    setLoading(false);
  };

  const fetchList = async () => {
    try {
      const r = await fetch('/api/submissions');
      const d = await r.json();
      if (r.ok) {
        setList(d.submissions || []);
        const scoresData: Record<string, Record<string, ScoreInfo>> = {};
        for (const s of d.submissions || []) {
          if (!scoresData[s.studentName]) scoresData[s.studentName] = {};
          if (s.grade) scoresData[s.studentName][s.homeworkTitle] = { grade: s.grade, bonus: s.bonus || 0, score: s.score || 0 };
        }
        setScores(scoresData);
      }
    } catch {}
  };

  const getStudentStatus = (studentName: string, homeworkTitle: string) => list.some(s => s.studentName === studentName && s.homeworkTitle === homeworkTitle);
  const getStudentScore = (studentName: string, homeworkTitle: string) => scores[studentName]?.[homeworkTitle];
  const getTotalScore = (studentName: string) => {
    const studentScores = scores[studentName];
    if (!studentScores) return 0;
    return Object.values(studentScores).reduce((sum, s) => sum + (s?.score || 0), 0);
  };
  const stats = HOMEWORK_LIST.map(hw => ({ title: hw, submitted: list.filter(s => s.homeworkTitle === hw).length, total: STUDENTS.length }));

  // 下载函数 - 直接打开链接
  const handleDownload = (filePath: string) => {
    window.open(`/api/download/${encodeURIComponent(filePath)}`, '_blank');
  };

  const handleBatchDownload = (homeworkTitle: string) => {
    window.open(`/api/batch-download/${encodeURIComponent(homeworkTitle)}`, '_blank');
  };

  const openScoreDialog = (studentName: string, homeworkTitle: string) => {
    const currentScore = getStudentScore(studentName, homeworkTitle);
    setEditingScore({ studentName, homeworkTitle, grade: currentScore?.grade || 'A', bonus: String(currentScore?.bonus || 0) });
    setShowScoreDialog(true);
  };

  const handleSaveScore = async () => {
    const bonus = parseFloat(editingScore.bonus) || 0;
    if (bonus < 0) { alert('额外加分不能为负数'); return; }
    try {
      const res = await fetch('/api/score', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ studentName: editingScore.studentName, homeworkTitle: editingScore.homeworkTitle, grade: editingScore.grade, bonus }) });
      if (res.ok) { setShowScoreDialog(false); fetchList(); } else { alert('保存失败'); }
    } catch { alert('网络错误'); }
  };

  const handleAutoScore = async () => {
    if (!autoScoreForm.homeworkTitle || !autoScoreForm.defaultGrade) { alert('请选择作业和默认等级'); return; }
    setAutoScoreLoading(true);
    try {
      const res = await fetch('/api/auto-score', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(autoScoreForm) });
      const data = await res.json();
      if (res.ok) { alert(data.message); setShowAutoScoreDialog(false); fetchList(); } else { alert(data.error); }
    } catch { alert('网络错误'); }
    setAutoScoreLoading(false);
  };

  const filteredList = adminFilter ? list.filter(s => s.homeworkTitle === adminFilter) : list;

  return (
    <div className="min-h-screen bg-gradient-to-br from-blue-50 to-purple-50 p-4">
      <div className="max-w-7xl mx-auto py-8">
        <div className="flex justify-between items-center mb-6">
          <h1 className="text-3xl font-bold text-transparent bg-clip-text bg-gradient-to-r from-blue-600 to-purple-600">23大数据 作业提交系统</h1>
          <div className="flex items-center gap-4">
            {isAdmin && <Badge className="bg-purple-600 text-white px-3 py-1">管理员</Badge>}
            {user && <><span className="text-sm">欢迎，<strong>{user.name}</strong> ({user.id})</span><Button variant="outline" size="sm" onClick={() => { setUser(null); localStorage.removeItem('homework_user'); }}><LogOut className="w-4 h-4 mr-1"/>退出学生登录</Button></>}
            <Button variant="outline" size="sm" onClick={handleLogout}><LogOut className="w-4 h-4 mr-1"/>退出</Button>
          </div>
        </div>
        
        {showLogin && (
          <div className="fixed inset-0 bg-black/50 flex items-center justify-center z-50">
            <Card className="w-full max-w-md shadow-xl">
              <CardHeader><CardTitle>{loginType === 'admin' ? '管理员登录' : '学生登录'}</CardTitle><CardDescription>{loginType === 'admin' ? '请输入管理员账号密码' : '请输入学号和密码登录'}</CardDescription></CardHeader>
              <CardContent>
                <div className="flex gap-2 mb-4"><Button variant={loginType === 'student' ? 'default' : 'outline'} className="flex-1" onClick={() => setLoginType('student')}>学生登录</Button><Button variant={loginType === 'admin' ? 'default' : 'outline'} className="flex-1" onClick={() => setLoginType('admin')}>管理员登录</Button></div>
                <form onSubmit={handleLogin} className="space-y-4">
                  <div><Label>{loginType === 'admin' ? '管理员账号' : '学号'}</Label><Input value={loginForm.studentId} onChange={e => setLoginForm(prev => ({ ...prev, studentId: e.target.value }))} placeholder={loginType === 'admin' ? '请输入管理员账号' : '请输入学号'} required /></div>
                  <div><Label>密码</Label><Input type="password" value={loginForm.password} onChange={e => setLoginForm(prev => ({ ...prev, password: e.target.value }))} placeholder={loginType === 'admin' ? '请输入管理员密码' : '默认密码为学号后6位'} required /></div>
                  {loginError && <Alert variant="destructive"><AlertDescription>{loginError}</AlertDescription></Alert>}
                  <div className="flex gap-2"><Button type="button" variant="outline" className="flex-1" onClick={() => { setShowLogin(false); setLoginError(''); }}>取消</Button><Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={loginLoading}>{loginLoading ? '登录中...' : '登录'}</Button></div>
                </form>
              </CardContent>
            </Card>
          </div>
        )}

        <Dialog open={showPasswordDialog} onOpenChange={setShowPasswordDialog}>
          <DialogContent>
            <DialogHeader><DialogTitle className="flex items-center gap-2"><KeyRound className="w-5 h-5" />{isFirstLogin ? '首次登录，请修改密码' : '修改密码'}</DialogTitle><DialogDescription>{isFirstLogin ? '为了账户安全，请修改默认密码' : '请输入原密码和新密码'}</DialogDescription></DialogHeader>
            <form onSubmit={handleChangePassword} className="space-y-4">
              <div><Label>原密码</Label><Input type="password" value={passwordForm.oldPassword} onChange={e => setPasswordForm(prev => ({ ...prev, oldPassword: e.target.value }))} placeholder="请输入原密码" required /></div>
              <div><Label>新密码</Label><Input type="password" value={passwordForm.newPassword} onChange={e => setPasswordForm(prev => ({ ...prev, newPassword: e.target.value }))} placeholder="请输入新密码（至少6位）" required /></div>
              <div><Label>确认新密码</Label><Input type="password" value={passwordForm.confirmPassword} onChange={e => setPasswordForm(prev => ({ ...prev, confirmPassword: e.target.value }))} placeholder="请再次输入新密码" required /></div>
              {passwordMsg && <Alert variant={passwordMsg.type === 'error' ? 'destructive' : 'default'}><AlertDescription>{passwordMsg.text}</AlertDescription></Alert>}
              <div className="flex gap-2">{!isFirstLogin && <Button type="button" variant="outline" className="flex-1" onClick={() => setShowPasswordDialog(false)}>取消</Button>}<Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={passwordLoading}>{passwordLoading ? '修改中...' : '确认修改'}</Button></div>
            </form>
          </DialogContent>
        </Dialog>

        <Dialog open={showScoreDialog} onOpenChange={setShowScoreDialog}>
          <DialogContent>
            <DialogHeader><DialogTitle className="flex items-center gap-2"><Star className="w-5 h-5 text-yellow-500" />评分</DialogTitle><DialogDescription>学生：{editingScore.studentName} | 作业：{editingScore.homeworkTitle}</DialogDescription></DialogHeader>
            <div className="space-y-4">
              <div><Label>等级</Label><div className="flex gap-2 mt-2">{['A', 'B', 'C', 'D'].map(g => (<Button key={g} type="button" variant={editingScore.grade === g ? 'default' : 'outline'} className={`flex-1 ${editingScore.grade === g ? GRADE_COLORS[g] + ' text-white' : ''}`} onClick={() => setEditingScore(prev => ({ ...prev, grade: g }))}><div className="text-center"><div className="font-bold">{g}</div><div className="text-xs opacity-80">{GRADE_SCORES[g]}分</div></div></Button>))}</div></div>
              <div><Label>额外加分（优秀作业奖励，默认0）</Label><Input type="number" min="0" step="0.5" value={editingScore.bonus} onChange={e => setEditingScore(prev => ({ ...prev, bonus: e.target.value }))} placeholder="0" /></div>
              <div className="p-3 bg-blue-50 rounded-lg"><div className="text-sm text-gray-600">本次得分：</div><div className="text-2xl font-bold text-blue-600">{(GRADE_SCORES[editingScore.grade] || 0) + (parseFloat(editingScore.bonus) || 0)} 分</div><div className="text-xs text-gray-500">= {GRADE_SCORES[editingScore.grade]}（{editingScore.grade}级）+ {parseFloat(editingScore.bonus) || 0}（奖励）</div></div>
              <div className="flex gap-2"><Button variant="outline" className="flex-1" onClick={() => setShowScoreDialog(false)}>取消</Button><Button className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" onClick={handleSaveScore}>保存</Button></div>
            </div>
          </DialogContent>
        </Dialog>

        <Dialog open={showAutoScoreDialog} onOpenChange={setShowAutoScoreDialog}>
          <DialogContent>
            <DialogHeader><DialogTitle className="flex items-center gap-2"><Zap className="w-5 h-5 text-yellow-500" />自动评分</DialogTitle><DialogDescription>批量为某次作业的所有提交打分</DialogDescription></DialogHeader>
            <div className="space-y-4">
              <div><Label>选择作业</Label><select value={autoScoreForm.homeworkTitle} onChange={e => setAutoScoreForm(prev => ({ ...prev, homeworkTitle: e.target.value }))} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm shadow-sm"><option value="">-- 请选择 --</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div>
              <div><Label>默认等级</Label><div className="flex gap-2 mt-2">{['A', 'B', 'C', 'D'].map(g => (<Button key={g} type="button" variant={autoScoreForm.defaultGrade === g ? 'default' : 'outline'} className={`flex-1 ${autoScoreForm.defaultGrade === g ? GRADE_COLORS[g] + ' text-white' : ''}`} onClick={() => setAutoScoreForm(prev => ({ ...prev, defaultGrade: g }))}><div className="text-center"><div className="font-bold">{g}</div><div className="text-xs opacity-80">{GRADE_SCORES[g]}分</div></div></Button>))}</div></div>
              <div className="flex items-center gap-2"><input type="checkbox" id="onlyUnscored" checked={autoScoreForm.onlyUnscored} onChange={e => setAutoScoreForm(prev => ({ ...prev, onlyUnscored: e.target.checked }))} className="w-4 h-4" /><Label htmlFor="onlyUnscored" className="text-sm">仅对未评分的提交生效</Label></div>
              <div className="flex gap-2"><Button variant="outline" className="flex-1" onClick={() => setShowAutoScoreDialog(false)}>取消</Button><Button className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" onClick={handleAutoScore} disabled={autoScoreLoading}>{autoScoreLoading ? '处理中...' : '开始'}</Button></div>
            </div>
          </DialogContent>
        </Dialog>

        <Card className="shadow-xl mb-6">
          <CardHeader><div className="flex justify-between items-center"><CardTitle className="text-lg">📊 提交统计（满分100分 = 8次作业 × 12.5分）</CardTitle>{isAdmin && <Button variant="outline" size="sm" onClick={() => setShowAutoScoreDialog(true)}><Zap className="w-4 h-4 mr-1" />自动评分</Button>}</div></CardHeader>
          <CardContent><div className="flex gap-4 flex-wrap">{stats.map(s => (<div key={s.title} className="text-center px-4 py-2 bg-gray-50 rounded-lg"><div className="text-sm font-medium">{s.title}</div><div className="text-lg font-bold text-blue-600">{s.submitted}/{s.total}</div>{isAdmin && s.submitted > 0 && <Button variant="ghost" size="sm" className="text-xs p-0 h-auto mt-1" onClick={() => handleBatchDownload(s.title)}><FolderDown className="w-3 h-3 mr-1" />打包下载</Button>}</div>))}</div></CardContent>
        </Card>

        <div className="grid lg:grid-cols-3 gap-6">
          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2">{isAdmin ? <Settings className="w-5 h-5 text-purple-600"/> : <Upload className="w-5 h-5 text-blue-600"/>}{isAdmin ? '管理员面板' : '提交作业'}</CardTitle></CardHeader>
            <CardContent>
              {isAdmin ? (
                <div className="space-y-4">
                  <div><Label>按作业筛选</Label><select value={adminFilter} onChange={e => setAdminFilter(e.target.value)} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm"><option value="">全部作业</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div>
                  <div className="text-sm text-gray-600">共 <strong>{filteredList.length}</strong> 条提交记录</div>
                  <div className="border rounded-lg max-h-[400px] overflow-y-auto">
                    {filteredList.length === 0 ? <div className="text-center py-8 text-gray-500">暂无记录</div> : 
                      <div className="divide-y">{filteredList.map(s => (
                        <div key={s.id} className="p-3 hover:bg-gray-50 flex justify-between items-center">
                          <div><div className="font-medium text-sm">{s.studentName}</div><div className="text-xs text-gray-500">{s.homeworkTitle} · {s.fileName}</div></div>
                          <div className="flex items-center gap-2">
                            {s.grade && <Badge className={`${GRADE_COLORS[s.grade]} text-white`}>{s.grade}{(s.bonus ?? 0) > 0 && <span className="ml-1">+{s.bonus}</span>}</Badge>}
                            <Button variant="outline" size="sm" onClick={() => handleDownload(s.filePath)}><Download className="w-4 h-4" /></Button>
                          </div>
                        </div>
                      ))}</div>}
                  </div>
                </div>
              ) : user ? (
                <form onSubmit={submit} className="space-y-4">
                  <div className="grid grid-cols-2 gap-4"><div><Label>姓名</Label><Input value={user.name} readOnly className="bg-gray-50"/></div><div><Label>学号</Label><Input value={user.id} readOnly className="bg-gray-50"/></div></div>
                  <div><Label>班级</Label><Input value={user.className} readOnly className="bg-gray-50"/></div>
                  <div><Label>作业次数 *</Label><select value={form.homeworkTitle} onChange={onHomeworkChange} className="flex h-9 w-full rounded-md border border-gray-300 bg-white px-3 py-1 text-sm" required><option value="">-- 请选择 --</option>{HOMEWORK_LIST.map(h => <option key={h} value={h}>{h}</option>)}</select></div>
                  <div><Label>说明（可选）</Label><Textarea name="description" value={form.description} onChange={onChange} rows={2}/></div>
                  <div><Label>文件 (仅 Word/PDF，≤10MB)</Label><div className="border-2 border-dashed border-gray-300 rounded-lg p-4 text-center hover:border-blue-500"><input id="fileInput" type="file" accept=".doc,.docx,.pdf" onChange={onFileChange} className="hidden"/><label htmlFor="fileInput" className="cursor-pointer"><Upload className="w-8 h-8 mx-auto text-gray-400 mb-1"/><p className="text-sm text-gray-600">点击选择文件</p></label></div>{file && <div className="flex items-center gap-2 p-2 bg-blue-50 rounded-lg mt-2"><FileText className="w-4 h-4 text-blue-600"/><span className="flex-1 text-sm truncate">{file.name}</span><Button type="button" variant="ghost" size="sm" onClick={() => setFile(null)}>✕</Button></div>}</div>
                  {msg && <Alert><AlertDescription className="flex items-center gap-2">{msg.type === 'success' && <CheckCircle2 className="w-4 h-4 text-green-600"/>}{msg.text}</AlertDescription></Alert>}
                  <div className="flex gap-2"><Button type="submit" className="flex-1 bg-gradient-to-r from-blue-600 to-purple-600" disabled={loading}>{loading ? '提交中...' : '提交作业'}</Button><Button type="button" variant="outline" onClick={() => setShowPasswordDialog(true)}><KeyRound className="w-4 h-4" /></Button></div>
                </form>
              ) : (
                <div className="text-center py-12 text-gray-500"><Upload className="w-12 h-12 mx-auto mb-3 opacity-30"/><p className="mb-4">请登录后提交作业</p><Button onClick={() => { setLoginType('student'); setShowLogin(true); }}><LogIn className="w-4 h-4 mr-2"/>学生登录</Button><div className="mt-4"><Button variant="outline" onClick={() => { setLoginType('admin'); setShowLogin(true); }}><Settings className="w-4 h-4 mr-2"/>管理员登录</Button></div></div>
              )}
            </CardContent>
          </Card>

          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2"><Trophy className="w-5 h-5 text-yellow-500"/>提交状态与成绩</CardTitle>{isAdmin && <CardDescription className="text-xs">点击已提交的格子可评分</CardDescription>}</CardHeader>
            <CardContent>
              <div className="flex items-center mb-3 pl-2"><div className="w-14 text-sm font-medium">姓名</div><div className="flex gap-1">{HOMEWORK_LIST.map((_, i) => (<div key={i} className="w-7 text-center text-xs text-gray-500">{i + 1}</div>))}</div><div className="w-12 text-center text-xs font-medium text-blue-600 ml-1">总分</div></div>
              <div className="space-y-2 max-h-[450px] overflow-y-auto">
                {STUDENTS.map(student => {
                  const total = getTotalScore(student.name);
                  return (
                    <div key={student.id} className={`flex items-center p-2 rounded-lg ${user && student.id === user.id ? 'bg-blue-50 border border-blue-200' : 'hover:bg-gray-50'}`}>
                      <div className="w-14 text-sm font-medium truncate">{student.name}</div>
                      <div className="flex gap-1">{HOMEWORK_LIST.map(hw => (<StatusCell key={hw} submitted={getStudentStatus(student.name, hw)} scoreInfo={getStudentScore(student.name, hw)} isAdmin={isAdmin} onEditScore={() => openScoreDialog(student.name, hw)} />))}</div>
                      <div className="w-12 text-center"><span className={`text-sm font-bold ${total >= 90 ? 'text-green-600' : total >= 60 ? 'text-blue-600' : 'text-gray-400'}`}>{total > 0 ? total.toFixed(1) : '-'}</span></div>
                    </div>
                  );
                })}
              </div>
              <div className="flex items-center gap-3 mt-4 pt-4 border-t text-xs flex-wrap">
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-green-500 flex items-center justify-center text-white font-bold">A</div> 12.5分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-blue-500 flex items-center justify-center text-white font-bold">B</div> 11分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-yellow-500 flex items-center justify-center text-white font-bold">C</div> 9.5分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-orange-500 flex items-center justify-center text-white font-bold">D</div> 8分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-gray-400 flex items-center justify-center text-white">?</div> 未评分</div>
                <div className="flex items-center gap-1"><div className="w-4 h-4 rounded-full bg-red-400"/> 未提交</div>
              </div>
            </CardContent>
          </Card>

          <Card className="shadow-xl">
            <CardHeader><CardTitle className="flex items-center gap-2"><FileText className="w-5 h-5 text-green-600"/>最近提交</CardTitle></CardHeader>
            <CardContent>
              {list.length === 0 ? (<div className="text-center py-12 text-gray-500"><FileText className="w-12 h-12 mx-auto mb-3 opacity-30"/><p>暂无记录</p></div>) : (
                <div className="space-y-2 max-h-[500px] overflow-y-auto">{list.map(s => (
                  <div key={s.id} className={`p-3 border rounded-lg bg-white hover:shadow-sm ${user && s.studentId === user.id ? 'border-blue-200 bg-blue-50' : ''}`}>
                    <div className="flex justify-between items-start mb-1">
                      <span className="font-medium text-sm">{s.studentName}</span>
                      <div className="flex items-center gap-2">
                        <Badge variant="secondary" className="text-xs">{s.homeworkTitle}</Badge>
                        {s.grade && <Badge className={`${GRADE_COLORS[s.grade]} text-white text-xs`}>{s.grade}{(s.bonus ?? 0) > 0 && <span className="ml-1">+{s.bonus}</span>}</Badge>}
                        {isAdmin && <Button variant="ghost" size="sm" className="h-6 w-6 p-0" onClick={() => handleDownload(s.filePath)}><Download className="w-3 h-3" /></Button>}
                      </div>
                    </div>
                    <div className="text-xs text-gray-500">{s.fileName}</div>
                    <div className="text-xs text-gray-400 mt-1">{new Date(s.submittedAt).toLocaleString('zh-CN')}</div>
                  </div>
                ))}</div>
              )}
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
ENDOFFILE

# 重新构建
cd /home/ubuntu
pnpm run build
pm2 restart homework
# 检查状态
sleep 3
echo "=== 服务状态 ==="
pm2 list
curl -I http://localhost:5000 | head -3
# 查看批量下载API
cat /home/ubuntu/src/app/api/batch-download/[homework]/route.ts
# 测试批量下载
cd /home/ubuntu
wget -O test.zip "http://localhost:5000/api/batch-download/第2次作业"
# 查看文件信息
ls -la test.zip
file test.zip
# 尝试解压
unzip -l test.zip 2>&1 | head -20
# 查看文件头（应该是 PK 开头）
hexdump -C test.zip | head -5
# 安装 archiver ZIP库
cd /home/ubuntu
pnpm add archiver
pnpm add -D @types/archiver
# 重写批量下载API
cat > /home/ubuntu/src/app/api/batch-download/[homework]/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { readFile } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';
import archiver from 'archiver';
import { Readable } from 'stream';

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

    // 使用 archiver 创建 ZIP
    const archive = archiver('zip', { zlib: { level: 5 } });
    const chunks: Buffer[] = [];

    archive.on('data', (chunk) => chunks.push(chunk));

    const archiveFinished = new Promise<Buffer>((resolve, reject) => {
      archive.on('end', () => resolve(Buffer.concat(chunks)));
      archive.on('error', reject);
    });

    // 添加文件到 ZIP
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
        'Content-Length': zipBuffer.length.toString()
      }
    });
  } catch (error) {
    console.error('Batch download error:', error);
    return NextResponse.json({ error: '批量下载失败' }, { status: 500 });
  }
}
EOF

# 重新构建
pnpm run build
pm2 restart homework
# 测试
sleep 3
rm -f test.zip
wget -O test.zip "http://localhost:5000/api/batch-download/第2次作业"
file test.zip
unzip -l test.zip | head -10
# 查看PM2状态和日志
pm2 list
pm2 logs homework --lines 20 --nostream
# 查看构建是否有错误
ls -la /home/ubuntu/node_modules/archiver 2>/dev/null || echo "archiver 未安装"
# 停止服务
pm2 stop homework
# 重新构建
cd /home/ubuntu
pnpm run build
# 查看构建结果
echo "=== 构建状态 ==="
ls -la .next/BUILD_ID 2>/dev/null && echo "构建成功" || echo "构建失败"
# 重启服务
pm2 restart homework
# 检查
sleep 3
curl -I http://localhost:5000 | head -3
# 安装缺失的依赖
cd /home/ubuntu
pnpm add @tailwindcss/postcss tailwindcss
# 检查 postcss 配置
cat postcss.config.mjs 2>/dev/null || cat postcss.config.js 2>/dev/null || echo "无 postcss 配置"
# 重新构建
pnpm run build
# 查看结果
ls -la .next/BUILD_ID 2>/dev/null && echo "构建成功" || echo "构建失败"
# 修复类型错误
cat > /home/ubuntu/src/app/api/batch-download/[homework]/route.ts << 'EOF'
import { NextRequest, NextResponse } from 'next/server';
import { readFile } from 'fs/promises';
import { existsSync } from 'fs';
import path from 'path';
import archiver from 'archiver';
import { Readable } from 'stream';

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

    // 使用 archiver 创建 ZIP
    const archive = archiver('zip', { zlib: { level: 5 } });
    const chunks: Buffer[] = [];

    archive.on('data', (chunk) => chunks.push(chunk));

    const archiveFinished = new Promise<Uint8Array>((resolve, reject) => {
      archive.on('end', () => resolve(new Uint8Array(Buffer.concat(chunks))));
      archive.on('error', reject);
    });

    // 添加文件到 ZIP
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
        'Content-Length': zipBuffer.length.toString()
      }
    });
  } catch (error) {
    console.error('Batch download error:', error);
    return NextResponse.json({ error: '批量下载失败' }, { status: 500 });
  }
}
EOF

# 重新构建
cd /home/ubuntu
pnpm run build
# 检查结果
ls -la .next/BUILD_ID 2>/dev/null && echo "构建成功" || echo "构建失败"
# 修复类型 - 使用 ArrayBuffer
cat > /home/ubuntu/src/app/api/batch-download/[homework]/route.ts << 'EOF'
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
EOF

# 重新构建
cd /home/ubuntu
pnpm run build
# 检查
ls -la .next/BUILD_ID 2>/dev/null && echo "构建成功" || echo "构建失败"
# 检查当前 Git 状态
cd /home/ubuntu
git status 2>/dev/null || echo "未初始化Git"
git remote -v 2>/dev/null || echo "无远程仓库"
# 初始化 Git
cd /home/ubuntu
git init
# 创建 .gitignore（排除不需要的文件）
cat > .gitignore << 'EOF'
node_modules/
.next/
uploads/
data/
*.log
*.zip
.env
.env.local
EOF

# 首次提交
git add .
git commit -m "Initial commit: 作业提交系统"
# 查看状态
git status
# 连接远程仓库
cd /home/ubuntu
git remote add origin https://github.com/supresherry-afk/homework-submit.git
# 推送代码到 GitHub
git push -u origin master
# 再试几次
cd /home/ubuntu
git push -u origin master
cd /home/ubuntu
git push -u origin master
# 检查是否有 SSH 密钥
ls -la ~/.ssh/id_rsa.pub 2>/dev/null || echo "需要生成密钥"
ssh-keygen -t rsa -b 4096 -C "311004@qq.com"
# 2. 查看公钥
cat ~/.ssh/id_rsa.pub
# 改用 SSH 地址
cd /home/ubuntu
git remote set-url origin git@github.com:supresherry-afk/homework-submit.git
# 测试 SSH 连接
ssh -T git@github.com
# 推送代码
git push -u origin master
# 1. 测试 SSH 连接，看详细错误
ssh -T git@github.com -v 2>&1 | tail -20
# 2. 确认公钥内容
echo "=== 公钥内容 ==="
cat ~/.ssh/id_rsa.pub
# 重新输出公钥（确保没有多余空格）
echo "$(cat ~/.ssh/id_rsa.pub)"
# 输出干净的公钥
cat ~/.ssh/id_rsa.pub
# 测试 SSH 连接
ssh -T git@github.com
# 如果成功，推送代码
cd /home/ubuntu
git remote set-url origin git@github.com:supresherry-afk/homework-submit.git
git push -u origin master
# 更新 .gitignore 排除大文件
cd /home/ubuntu
cat >> .gitignore << 'EOF'
.local/
*.docx
*.zip
EOF

# 从 Git 历史中移除大文件
git rm -r --cached .local/ 2>/dev/null
git rm --cached test.docx 2>/dev/null
# 重新提交
git add .gitignore
git commit -m "chore: 排除大文件"
# 推送
git push -u origin master
# 删除旧的 Git 历史，重新开始
cd /home/ubuntu
rm -rf .git
# 重新初始化
git init
git add .
git commit -m "Initial commit: 作业提交系统"
# 推送（需要强制推送）
git remote add origin git@github.com:supresherry-afk/homework-submit.git
git push -u origin master --force
