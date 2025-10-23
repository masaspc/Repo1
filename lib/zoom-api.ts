/**
 * Zoom Phone API Client
 * Zoom Phone APIと通信するためのクライアントライブラリ
 */

interface ZoomAuthToken {
  access_token: string;
  token_type: string;
  expires_in: number;
  scope: string;
}

interface CallLog {
  id: string;
  caller_number: string;
  caller_number_type: number;
  caller_name: string;
  callee_number: string;
  callee_number_type: number;
  callee_name: string;
  direction: 'inbound' | 'outbound';
  duration: number;
  result: string;
  date_time: string;
  path: string;
}

interface CallLogsResponse {
  from: string;
  to: string;
  page_size: number;
  next_page_token?: string;
  call_logs: CallLog[];
}

interface RecordingTranscript {
  id: string;
  status: string;
  transcript_lines?: Array<{
    speaker: string;
    text: string;
    start_time: number;
    end_time: number;
  }>;
}

interface RecordingSummary {
  summary_title: string;
  summary_overview: string;
  summary_details: Array<{
    summary_point_title: string;
    summary_point_details: string;
  }>;
  next_steps: Array<{
    next_step_title: string;
    next_step_details: string;
  }>;
}

class ZoomPhoneAPI {
  private accountId: string;
  private clientId: string;
  private clientSecret: string;
  private accessToken: string | null = null;
  private tokenExpiry: number = 0;

  constructor() {
    this.accountId = process.env.ZOOM_ACCOUNT_ID || '';
    this.clientId = process.env.ZOOM_CLIENT_ID || '';
    this.clientSecret = process.env.ZOOM_CLIENT_SECRET || '';

    if (!this.accountId || !this.clientId || !this.clientSecret) {
      throw new Error('Zoom API credentials are not configured');
    }
  }

  /**
   * OAuth 2.0 トークンを取得
   */
  private async getAccessToken(): Promise<string> {
    // トークンがまだ有効な場合は再利用
    if (this.accessToken && Date.now() < this.tokenExpiry) {
      return this.accessToken;
    }

    const credentials = Buffer.from(
      `${this.clientId}:${this.clientSecret}`
    ).toString('base64');

    const response = await fetch(
      `https://zoom.us/oauth/token?grant_type=account_credentials&account_id=${this.accountId}`,
      {
        method: 'POST',
        headers: {
          Authorization: `Basic ${credentials}`,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      }
    );

    if (!response.ok) {
      throw new Error(`Failed to get access token: ${response.statusText}`);
    }

    const data: ZoomAuthToken = await response.json();
    this.accessToken = data.access_token;
    // トークン有効期限を現在時刻 + expires_in（秒）- 5分のバッファ
    this.tokenExpiry = Date.now() + (data.expires_in - 300) * 1000;

    return this.accessToken;
  }

  /**
   * コールログ一覧を取得
   */
  async getCallLogs(params?: {
    pageSize?: number;
    from?: string;
    to?: string;
    nextPageToken?: string;
  }): Promise<CallLogsResponse> {
    const token = await this.getAccessToken();

    const queryParams = new URLSearchParams({
      page_size: (params?.pageSize || 30).toString(),
      ...(params?.from && { from: params.from }),
      ...(params?.to && { to: params.to }),
      ...(params?.nextPageToken && { next_page_token: params.nextPageToken }),
    });

    const response = await fetch(
      `https://api.zoom.us/v2/phone/call_history?${queryParams}`,
      {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }
    );

    if (!response.ok) {
      throw new Error(`Failed to get call logs: ${response.statusText}`);
    }

    return await response.json();
  }

  /**
   * 特定のコールログの詳細を取得
   */
  async getCallLogDetail(callLogId: string): Promise<CallLog> {
    const token = await this.getAccessToken();

    const response = await fetch(
      `https://api.zoom.us/v2/phone/call_history/${callLogId}`,
      {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }
    );

    if (!response.ok) {
      throw new Error(`Failed to get call log detail: ${response.statusText}`);
    }

    return await response.json();
  }

  /**
   * 録音の文字起こしを取得
   */
  async getRecordingTranscript(recordingId: string): Promise<RecordingTranscript> {
    const token = await this.getAccessToken();

    const response = await fetch(
      `https://api.zoom.us/v2/phone/recording/${recordingId}/transcript`,
      {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }
    );

    if (!response.ok) {
      throw new Error(`Failed to get recording transcript: ${response.statusText}`);
    }

    return await response.json();
  }

  /**
   * 録音の要約を取得
   */
  async getRecordingSummary(recordingId: string): Promise<RecordingSummary> {
    const token = await this.getAccessToken();

    const response = await fetch(
      `https://api.zoom.us/v2/phone/recording/${recordingId}/ai_summary`,
      {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      }
    );

    if (!response.ok) {
      throw new Error(`Failed to get recording summary: ${response.statusText}`);
    }

    return await response.json();
  }
}

export default ZoomPhoneAPI;
export type { CallLog, CallLogsResponse, RecordingTranscript, RecordingSummary };
