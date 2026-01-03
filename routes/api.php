<?php

use App\Http\Controllers\AuthController;
use App\Http\Controllers\FaceVerificationController;
use App\Http\Controllers\PresensiController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:api');

// Authentication Routes
Route::prefix('auth')->group(function () {
    // Public routes
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);

    // Protected routes
    Route::middleware('auth:api')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/profile', [AuthController::class, 'profile']);
    });
});

// Presensi Routes
Route::prefix('presensi')->middleware('auth:api')->group(function () {
    Route::post('/masuk', [PresensiController::class, 'clockIn']);
    Route::post('/pulang', [PresensiController::class, 'clockOut']);
    Route::get('/history', [PresensiController::class, 'index']);
    Route::get('/today', [PresensiController::class, 'today']);
});

// Face enrollment proxy to Python service
Route::middleware('auth:api')->group(function () {
    Route::post('/face/verify', [FaceVerificationController::class, 'verify']);
});
