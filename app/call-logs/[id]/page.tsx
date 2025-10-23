'use client';

import { useEffect, useState } from 'react';
import { useParams, useRouter } from 'next/navigation';
import Link from 'next/link';
import type { CallLog, RecordingTranscript, RecordingSummary } from '@/lib/zoom-api';

export default function CallLogDetail() {
  const params = useParams();
  const router = useRouter();
  const callLogId = params.id as string;

  const [callLog, setCallLog] = useState<CallLog | null>(null);
  const [transcript, setTranscript] = useState<RecordingTranscript | null>(null);
  const [summary, setSummary] = useState<RecordingSummary | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [activeTab, setActiveTab] = useState<'details' | 'transcript' | 'summary'>('details');

  useEffect(() => {
    fetchCallLogDetail();
  }, [callLogId]);

  const fetchCallLogDetail = async () => {
    setLoading(true);
    setError(null);

    try {
      // コールログ詳細を取得
      const response = await fetch(`/api/call-logs/${callLogId}`);
      if (!response.ok) {
        throw new Error('コールログの詳細取得に失敗しました');
      }
      const logData: CallLog = await response.json();
      setCallLog(logData);

      // 録音IDがある場合は、文字起こしと要約を取得
      // 注: Zoom Phone APIでは、録音IDはcall_logのpath や recording_idフィールドから取得する必要がある
      // ここでは仮にcall_logにrecording_idがあると仮定
      const recordingId = (logData as any).recording_id;
      if (recordingId) {
        // 文字起こしを取得
        try {
          const transcriptResponse = await fetch(`/api/recordings/${recordingId}/transcript`);
          if (transcriptResponse.ok) {
            const transcriptData = await transcriptResponse.json();
            setTranscript(transcriptData);
          }
        } catch (err) {
          console.error('文字起こしの取得に失敗:', err);
        }

        // 要約を取得
        try {
          const summaryResponse = await fetch(`/api/recordings/${recordingId}/summary`);
          if (summaryResponse.ok) {
            const summaryData = await summaryResponse.json();
            setSummary(summaryData);
          }
        } catch (err) {
          console.error('要約の取得に失敗:', err);
        }
      }
    } catch (err) {
      setError(err instanceof Error ? err.message : '不明なエラーが発生しました');
    } finally {
      setLoading(false);
    }
  };

  const formatDuration = (seconds: number): string => {
    const minutes = Math.floor(seconds / 60);
    const remainingSeconds = seconds % 60;
    return `${minutes}分${remainingSeconds}秒`;
  };

  const formatDateTime = (dateTimeStr: string): string => {
    const date = new Date(dateTimeStr);
    return new Intl.DateTimeFormat('ja-JP', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit',
    }).format(date);
  };

  const formatTime = (seconds: number): string => {
    const minutes = Math.floor(seconds / 60);
    const remainingSeconds = Math.floor(seconds % 60);
    return `${minutes}:${remainingSeconds.toString().padStart(2, '0')}`;
  };

  if (loading) {
    return (
      <main className="min-h-screen p-8">
        <div className="max-w-7xl mx-auto">
          <div className="text-center py-12">
            <div className="inline-block animate-spin rounded-full h-12 w-12 border-b-2 border-gray-900"></div>
            <p className="mt-4 text-gray-600">読み込み中...</p>
          </div>
        </div>
      </main>
    );
  }

  if (error || !callLog) {
    return (
      <main className="min-h-screen p-8">
        <div className="max-w-7xl mx-auto">
          <div className="bg-red-50 border border-red-200 rounded-lg p-6">
            <p className="text-red-800">エラー: {error || 'コールログが見つかりません'}</p>
            <div className="mt-4 space-x-4">
              <button
                onClick={() => fetchCallLogDetail()}
                className="px-4 py-2 bg-red-600 text-white rounded hover:bg-red-700"
              >
                再試行
              </button>
              <Link
                href="/"
                className="inline-block px-4 py-2 bg-gray-600 text-white rounded hover:bg-gray-700"
              >
                一覧に戻る
              </Link>
            </div>
          </div>
        </div>
      </main>
    );
  }

  return (
    <main className="min-h-screen p-8 bg-gray-50">
      <div className="max-w-7xl mx-auto">
        {/* ヘッダー */}
        <div className="mb-6">
          <Link
            href="/"
            className="inline-flex items-center text-blue-600 hover:text-blue-800 mb-4"
          >
            ← 一覧に戻る
          </Link>
          <h1 className="text-3xl font-bold text-gray-900">コールログ詳細</h1>
        </div>

        {/* タブナビゲーション */}
        <div className="bg-white rounded-t-lg shadow-sm border-b border-gray-200">
          <nav className="flex space-x-8 px-6" aria-label="Tabs">
            <button
              onClick={() => setActiveTab('details')}
              className={`py-4 px-1 border-b-2 font-medium text-sm ${
                activeTab === 'details'
                  ? 'border-blue-500 text-blue-600'
                  : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
              }`}
            >
              詳細情報
            </button>
            {transcript && (
              <button
                onClick={() => setActiveTab('transcript')}
                className={`py-4 px-1 border-b-2 font-medium text-sm ${
                  activeTab === 'transcript'
                    ? 'border-blue-500 text-blue-600'
                    : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                }`}
              >
                文字起こし
              </button>
            )}
            {summary && (
              <button
                onClick={() => setActiveTab('summary')}
                className={`py-4 px-1 border-b-2 font-medium text-sm ${
                  activeTab === 'summary'
                    ? 'border-blue-500 text-blue-600'
                    : 'border-transparent text-gray-500 hover:text-gray-700 hover:border-gray-300'
                }`}
              >
                要約
              </button>
            )}
          </nav>
        </div>

        {/* タブコンテンツ */}
        <div className="bg-white rounded-b-lg shadow-lg p-6">
          {activeTab === 'details' && (
            <div className="space-y-6">
              <div className="grid grid-cols-2 gap-6">
                <div>
                  <h3 className="text-sm font-medium text-gray-500">発信者</h3>
                  <p className="mt-1 text-lg font-semibold text-gray-900">
                    {callLog.caller_name || '不明'}
                  </p>
                  <p className="text-sm text-gray-600">{callLog.caller_number}</p>
                </div>
                <div>
                  <h3 className="text-sm font-medium text-gray-500">受信者</h3>
                  <p className="mt-1 text-lg font-semibold text-gray-900">
                    {callLog.callee_name || '不明'}
                  </p>
                  <p className="text-sm text-gray-600">{callLog.callee_number}</p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-6">
                <div>
                  <h3 className="text-sm font-medium text-gray-500">通話方向</h3>
                  <p className="mt-1 text-lg text-gray-900">
                    <span
                      className={`px-3 py-1 inline-flex text-sm font-semibold rounded-full ${
                        callLog.direction === 'inbound'
                          ? 'bg-green-100 text-green-800'
                          : 'bg-blue-100 text-blue-800'
                      }`}
                    >
                      {callLog.direction === 'inbound' ? '着信' : '発信'}
                    </span>
                  </p>
                </div>
                <div>
                  <h3 className="text-sm font-medium text-gray-500">通話時間</h3>
                  <p className="mt-1 text-lg text-gray-900">{formatDuration(callLog.duration)}</p>
                </div>
              </div>

              <div className="grid grid-cols-2 gap-6">
                <div>
                  <h3 className="text-sm font-medium text-gray-500">日時</h3>
                  <p className="mt-1 text-lg text-gray-900">{formatDateTime(callLog.date_time)}</p>
                </div>
                <div>
                  <h3 className="text-sm font-medium text-gray-500">ステータス</h3>
                  <p className="mt-1 text-lg text-gray-900">{callLog.result}</p>
                </div>
              </div>

              {callLog.path && (
                <div>
                  <h3 className="text-sm font-medium text-gray-500">通話経路</h3>
                  <p className="mt-1 text-sm text-gray-900 font-mono bg-gray-50 p-3 rounded">
                    {callLog.path}
                  </p>
                </div>
              )}
            </div>
          )}

          {activeTab === 'transcript' && transcript && (
            <div className="space-y-4">
              <h2 className="text-xl font-bold text-gray-900 mb-4">文字起こし</h2>
              {transcript.status === 'completed' && transcript.transcript_lines ? (
                <div className="space-y-4">
                  {transcript.transcript_lines.map((line, index) => (
                    <div
                      key={index}
                      className="flex space-x-4 p-4 bg-gray-50 rounded-lg hover:bg-gray-100"
                    >
                      <div className="flex-shrink-0 w-24 text-sm text-gray-500">
                        {formatTime(line.start_time)}
                      </div>
                      <div className="flex-grow">
                        <p className="text-sm font-medium text-gray-900 mb-1">{line.speaker}</p>
                        <p className="text-gray-700">{line.text}</p>
                      </div>
                    </div>
                  ))}
                </div>
              ) : (
                <div className="text-center py-8 bg-gray-50 rounded-lg">
                  <p className="text-gray-600">
                    {transcript.status === 'processing'
                      ? '文字起こし処理中...'
                      : '文字起こしは利用できません'}
                  </p>
                </div>
              )}
            </div>
          )}

          {activeTab === 'summary' && summary && (
            <div className="space-y-6">
              <div>
                <h2 className="text-2xl font-bold text-gray-900 mb-2">{summary.summary_title}</h2>
                <p className="text-gray-700 text-lg">{summary.summary_overview}</p>
              </div>

              {summary.summary_details && summary.summary_details.length > 0 && (
                <div>
                  <h3 className="text-xl font-bold text-gray-900 mb-4">詳細</h3>
                  <div className="space-y-4">
                    {summary.summary_details.map((detail, index) => (
                      <div key={index} className="bg-blue-50 p-4 rounded-lg">
                        <h4 className="font-semibold text-gray-900 mb-2">
                          {detail.summary_point_title}
                        </h4>
                        <p className="text-gray-700">{detail.summary_point_details}</p>
                      </div>
                    ))}
                  </div>
                </div>
              )}

              {summary.next_steps && summary.next_steps.length > 0 && (
                <div>
                  <h3 className="text-xl font-bold text-gray-900 mb-4">次のステップ</h3>
                  <div className="space-y-4">
                    {summary.next_steps.map((step, index) => (
                      <div key={index} className="bg-green-50 p-4 rounded-lg">
                        <h4 className="font-semibold text-gray-900 mb-2">{step.next_step_title}</h4>
                        <p className="text-gray-700">{step.next_step_details}</p>
                      </div>
                    ))}
                  </div>
                </div>
              )}
            </div>
          )}

          {activeTab === 'transcript' && !transcript && (
            <div className="text-center py-12 bg-gray-50 rounded-lg">
              <p className="text-gray-600">この通話には文字起こしがありません</p>
            </div>
          )}

          {activeTab === 'summary' && !summary && (
            <div className="text-center py-12 bg-gray-50 rounded-lg">
              <p className="text-gray-600">この通話には要約がありません</p>
            </div>
          )}
        </div>
      </div>
    </main>
  );
}
