<?php

namespace App\Http\Controllers;

use App\Models\Presensi;
use Illuminate\Http\Request;
use Carbon\Carbon;
use GuzzleHttp\Client;
use GuzzleHttp\Exception\GuzzleException;

class PresensiController extends Controller
{
    /**
     * Clock in (presensi masuk)
     */
    public function clockIn(Request $request)
    {
        $user = $request->user();

        // Foto wajib untuk verifikasi wajah (dikirim ke layanan Python /verify)
        $request->validate([
            'image' => 'required|image|max:5120',
        ]);

        // Set timezone to WIB (Asia/Jakarta)
        $now = Carbon::now('Asia/Jakarta');
        $today = $now->format('Y-m-d');
        $currentTime = $now->format('H:i');
        $dayOfWeek = $now->dayOfWeek; // 0 = Sunday, 1 = Monday, ..., 6 = Saturday

        // // Validate day (Monday to Friday only)
        // if ($dayOfWeek == 0 || $dayOfWeek == 6) {
        //     return response()->json([
        //         'success' => false,
        //         'message' => 'Presensi hanya dapat dilakukan pada hari Senin hingga Jumat'
        //     ], 400);
        // }

        // // Validate time (08:00 - 16:00 WIB)
        // if ($currentTime < '08:00' || $currentTime > '16:00') {
        //     return response()->json([
        //         'success' => false,
        //         'message' => 'Presensi hanya dapat dilakukan antara jam 08:00 - 16:00 WIB'
        //     ], 400);
        // }

        // Check if already clocked in today
        $existingPresensi = Presensi::where('user_id', $user->id)
            ->where('tanggal', $today)
            ->first();

        if ($existingPresensi && $existingPresensi->waktu_masuk) {
            return response()->json([
                'success' => false,
                'message' => 'Anda sudah melakukan presensi masuk hari ini',
                'data' => $existingPresensi
            ], 400);
        }

        // Proxy verifikasi wajah ke layanan Python
        $verifyResult = $this->proxyFaceVerify($user->id, $request->file('image'));
        if (!$verifyResult['ok']) {
            return response()->json([
                'success' => false,
                'message' => 'Verifikasi wajah gagal',
                'error' => $verifyResult['error'],
                'body' => $verifyResult['body'],
            ], $verifyResult['status']);
        }

        if (!$verifyResult['match']) {
            return response()->json([
                'success' => false,
                'message' => 'Verifikasi wajah tidak cocok',
                'face_verify_match' => false,
            ], 400);
        }

        // Create or update presensi (hanya jika verifikasi match)
        $presensi = Presensi::updateOrCreate(
            [
                'user_id' => $user->id,
                'tanggal' => $today
            ],
            [
                'nip' => $user->nip,
                'nama' => $user->nama_lengkap,
                'waktu_masuk' => $now
            ]
        );

        return response()->json([
            'success' => true,
            'message' => 'Presensi masuk berhasil dicatat',
            'data' => $presensi,
            'face_verify_match' => $verifyResult['match'],
        ], 201);
    }

    /**
     * Clock out (presensi pulang)
     */
    public function clockOut(Request $request)
    {
        $user = $request->user();

        // Foto wajib untuk verifikasi wajah (dikirim ke layanan Python /verify)
        $request->validate([
            'image' => 'required|image|max:5120',
        ]);

        // Set timezone to WIB (Asia/Jakarta)
        $now = Carbon::now('Asia/Jakarta');
        $today = $now->format('Y-m-d');
        $currentTime = $now->format('H:i');
        $dayOfWeek = $now->dayOfWeek;

        // Validate day (Monday to Friday only)
        // if ($dayOfWeek == 0 || $dayOfWeek == 6) {
        //     return response()->json([
        //         'success' => false,
        //         'message' => 'Presensi hanya dapat dilakukan pada hari Senin hingga Jumat'
        //     ], 400);
        // }

        // // Validate time (08:00 - 16:00 WIB)
        // if ($currentTime < '08:00' || $currentTime > '16:00') {
        //     return response()->json([
        //         'success' => false,
        //         'message' => 'Presensi hanya dapat dilakukan antara jam 08:00 - 16:00 WIB'
        //     ], 400);
        // }

        // Check if already clocked in
        $presensi = Presensi::where('user_id', $user->id)
            ->where('tanggal', $today)
            ->first();

        if (!$presensi || !$presensi->waktu_masuk) {
            return response()->json([
                'success' => false,
                'message' => 'Anda belum melakukan presensi masuk hari ini'
            ], 400);
        }

        if ($presensi->waktu_pulang) {
            return response()->json([
                'success' => false,
                'message' => 'Anda sudah melakukan presensi pulang hari ini',
                'data' => $presensi
            ], 400);
        }

        // Proxy verifikasi wajah ke layanan Python
        $verifyResult = $this->proxyFaceVerify($user->id, $request->file('image'));
        if (!$verifyResult['ok']) {
            return response()->json([
                'success' => false,
                'message' => 'Verifikasi wajah gagal',
                'error' => $verifyResult['error'],
                'body' => $verifyResult['body'],
            ], $verifyResult['status']);
        }

        if (!$verifyResult['match']) {
            return response()->json([
                'success' => false,
                'message' => 'Verifikasi wajah tidak cocok',
                'face_verify_match' => false,
            ], 400);
        }

        // Update waktu pulang (hanya jika verifikasi match)
        $presensi->waktu_pulang = $now;
        $presensi->save();

        return response()->json([
            'success' => true,
            'message' => 'Presensi pulang berhasil dicatat',
            'data' => $presensi,
            'face_verify_match' => $verifyResult['match'],
        ], 200);
    }

    /**
     * Proxy to Python face verification service (/verify).
     */
    private function proxyFaceVerify(string $userId, $imageFile): array
    {
        $baseUri = rtrim(config('services.face_api.base_uri', 'http://127.0.0.1:8000'), '/');
        $client = new Client([
            'base_uri' => $baseUri,
            'timeout' => 15,
        ]);

        try {
            $response = $client->post('/verify', [
                'multipart' => [
                    [
                        'name' => 'user_id',
                        'contents' => $userId,
                    ],
                    [
                        'name' => 'image',
                        'contents' => fopen($imageFile->getPathname(), 'r'),
                        'filename' => $imageFile->getClientOriginalName(),
                    ],
                ],
            ]);

            $payload = json_decode((string) $response->getBody(), true) ?? [];
            $match = isset($payload['match']) ? (bool) $payload['match'] : false;

            return [
                'ok' => true,
                'status' => $response->getStatusCode(),
                'payload' => $payload,
                'match' => $match,
                'error' => null,
                'body' => null,
            ];
        } catch (GuzzleException $e) {
            $status = method_exists($e, 'getResponse') && $e->getResponse() ? $e->getResponse()->getStatusCode() : 502;
            $body = method_exists($e, 'getResponse') && $e->getResponse() ? (string) $e->getResponse()->getBody() : null;

            return [
                'ok' => false,
                'status' => $status,
                'payload' => null,
                'match' => false,
                'error' => $e->getMessage(),
                'body' => $body,
            ];
        }
    }

    /**
     * Get user's attendance history
     */
    public function index(Request $request)
    {
        $user = $request->user();

        $presensis = Presensi::where('user_id', $user->id)
            ->orderBy('tanggal', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Data presensi berhasil diambil',
            'data' => $presensis
        ], 200);
    }

    /**
     * Get today's attendance
     */
    public function today(Request $request)
    {
        $user = $request->user();
        $today = Carbon::now('Asia/Jakarta')->format('Y-m-d');

        $presensi = Presensi::where('user_id', $user->id)
            ->where('tanggal', $today)
            ->first();

        if (!$presensi) {
            return response()->json([
                'success' => true,
                'message' => 'Belum ada presensi hari ini',
                'data' => null
            ], 200);
        }

        return response()->json([
            'success' => true,
            'message' => 'Data presensi hari ini',
            'data' => $presensi
        ], 200);
    }
}
