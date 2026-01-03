<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use GuzzleHttp\Client;
use GuzzleHttp\Exception\GuzzleException;

class FaceVerificationController extends Controller
{
    /**
     * Enroll face angle by proxying to Python service (/enroll-angle).
     */
    public function verify(Request $request)
    {
        $user = $request->user();

        $request->validate([
            // 'angle_type' => 'required|string',
            'photos' => 'required|array|min:1',
            'photos.*' => 'required|image|max:5120',
        ]);

        $userId = (string) $user->id;

        $baseUri = rtrim(config('services.face_api.base_uri', 'http://127.0.0.1:8000'), '/');
        $client = new Client([
            'base_uri' => $baseUri,
            'timeout' => 15,
        ]);

        try {
            // Kirim satu per satu karena endpoint tidak mendukung multiple upload
            foreach ($request->file('photos') as $photo) {
                $client->post('/enroll-angle', [
                    'multipart' => [
                        [
                            'name' => 'user_id',
                            'contents' => $userId,
                        ],
                        [
                            'name' => 'angle_type',
                            'contents' => "asaaaaaaaa",
                        ],
                        [
                            'name' => 'image',
                            'contents' => fopen($photo->getPathname(), 'r'),
                            'filename' => $photo->getClientOriginalName(),
                        ],
                    ],
                ]);
            }

            // Tandai user sudah terverifikasi setelah semua foto terkirim
            $user->is_face_verified = true;
            $user->save();

            return response()->json([
                'is_face_verified' => true,
            ], 200);
        } catch (GuzzleException $e) {
            $status = method_exists($e, 'getResponse') && $e->getResponse() ? $e->getResponse()->getStatusCode() : 502;
            $body = method_exists($e, 'getResponse') && $e->getResponse() ? (string) $e->getResponse()->getBody() : null;

            return response()->json([
                'is_face_verified' => false,
            ], $status);
        }
    }
}
