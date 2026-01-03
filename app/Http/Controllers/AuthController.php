<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rules\Password;

class AuthController extends Controller
{
    /**
     * Register a new user
     *
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nama_lengkap' => 'required|string|min:3',
            'nip' => 'required|string|unique:users,nip',
            'email' => 'required|email|unique:users,email',
            'password' => ['required', 'confirmed', Password::min(8)],
            'no_tlpn' => 'nullable|string',
            'jabatan' => 'nullable|string',
            'departemen' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 'error',
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 400);
        }

        $user = User::create([
            'nama_lengkap' => $request->nama_lengkap,
            'nip' => $request->nip,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'no_tlpn' => $request->no_tlpn,
            'jabatan' => $request->jabatan,
            'departemen' => $request->departemen,
            'role' => 'user',
        ]);

        $token = $user->createToken('auth_token')->accessToken;

        return response()->json([
            'status' => 'success',
            'message' => 'User registered successfully',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'nama_lengkap' => $user->nama_lengkap,
                    'nip' => $user->nip,
                    'email' => $user->email,
                    'no_tlpn' => $user->no_tlpn,
                    'jabatan' => $user->jabatan,
                    'departemen' => $user->departemen,
                    'role' => $user->role,
                    'is_face_verified' => (bool) $user->is_face_verified,
                    'created_at' => $user->created_at->toISOString(),
                ],
                'token' => $token
            ]
        ], 201);
    }

    /**
     * Login user
     *
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'nip' => 'required|string',
            'password' => 'required',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'status' => 'error',
                'message' => 'Validation failed',
                'errors' => $validator->errors()
            ], 400);
        }

        if (!Auth::attempt($request->only('nip', 'password'))) {
            return response()->json([
                'status' => 'error',
                'message' => 'Invalid NIP or password'
            ], 401);
        }

        $user = Auth::user();
        $token = $user->createToken('auth_token')->accessToken;

        return response()->json([
            'status' => 'success',
            'message' => 'Login successful',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'nama_lengkap' => $user->nama_lengkap,
                    'nip' => $user->nip,
                    'email' => $user->email,
                    'no_tlpn' => $user->no_tlpn,
                    'jabatan' => $user->jabatan,
                    'departemen' => $user->departemen,
                    'role' => $user->role,
                    'is_face_verified' => (bool) $user->is_face_verified,
                ],
                'token' => $token
            ]
        ], 200);
    }

    /**
     * Logout user
     *
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function logout(Request $request)
    {
        $request->user()->token()->revoke();

        return response()->json([
            'status' => 'success',
            'message' => 'Logout successful'
        ], 200);
    }

    /**
     * Get authenticated user profile
     *
     * @param Request $request
     * @return \Illuminate\Http\JsonResponse
     */
    public function profile(Request $request)
    {
        $user = $request->user();

        return response()->json([
            'status' => 'success',
            'data' => [
                'user' => [
                    'id' => $user->id,
                    'name' => $user->name,
                    'nama_lengkap' => $user->nama_lengkap,
                    'nip' => $user->nip,
                    'email' => $user->email,
                    'no_tlpn' => $user->no_tlpn,
                    'jabatan' => $user->jabatan,
                    'departemen' => $user->departemen,
                    'role' => $user->role,
                    'is_face_verified' => (bool) $user->is_face_verified,
                    'created_at' => $user->created_at->toISOString(),
                ]
            ]
        ], 200);
    }
}
