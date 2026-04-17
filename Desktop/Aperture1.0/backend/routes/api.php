<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\PostController;
use App\Http\Controllers\LikeController;
use App\Http\Controllers\FollowController;
use App\Http\Controllers\ChatController;
use App\Http\Controllers\UserController;

/*
|--------------------------------------------------------------------------
| RUTAS PÚBLICAS
|--------------------------------------------------------------------------
*/

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::get('/test', function () {
    return response()->json([
        'status' => 'ok',
        'message' => 'API funcionando'
    ]);
});
/*
|-------------------------
| WEBAUTHN (Public)
|-------------------------
*/
Route::post('/webauthn/login/challenge', [\App\Http\Controllers\WebauthnController::class, 'getLoginArgs']);
Route::post('/webauthn/login/verify', [\App\Http\Controllers\WebauthnController::class, 'processLogin']);

/*
|--------------------------------------------------------------------------
| RUTAS PROTEGIDAS (JWT)
|--------------------------------------------------------------------------
*/

Route::middleware('auth:api')->group(function () {

    /*
    |-------------------------
    | ADMIN DASHBOARD
    |-------------------------
    */
    Route::prefix('admin')->group(function() {
        Route::get('/users', [\App\Http\Controllers\AdminController::class, 'getUsers']);
        Route::get('/stats', [\App\Http\Controllers\AdminController::class, 'getStats']);
        Route::get('/posts', [\App\Http\Controllers\AdminController::class, 'getPosts']);
        
        Route::get('/users/{id}', [\App\Http\Controllers\AdminController::class, 'getUser']);
        Route::put('/users/{id}', [\App\Http\Controllers\AdminController::class, 'updateUser']);
        Route::delete('/posts/{id}', [\App\Http\Controllers\AdminController::class, 'deletePost']);
    });

    /*
    |-------------------------
    | WEBAUTHN (Protected)
    |-------------------------
    */
    Route::post('/webauthn/register/challenge', [\App\Http\Controllers\WebauthnController::class, 'getRegisterArgs']);
    Route::post('/webauthn/register/verify', [\App\Http\Controllers\WebauthnController::class, 'processRegister']);

    /*
    |-------------------------
    | USER
    |-------------------------
    */
    Route::get('/me', function () {
        $user = auth()->user();
        if ($user) {
            $user->has_passkey = \App\Models\WebauthnCredential::where('user_id', $user->id)->exists();
        }
        return $user;
    });
    Route::get('/users/search', [UserController::class, 'search']);
    Route::get('/users/{username}', [UserController::class, 'show']);
    Route::post('/users/me', [UserController::class, 'update']);

    /*
    |-------------------------
    | POSTS
    |-------------------------
    */
    Route::get('/posts', [PostController::class, 'index']);
    Route::post('/posts', [PostController::class, 'store']);
    Route::get('/posts/{id}', [PostController::class, 'show']);

    /*
    |-------------------------
    | LIKES
    |-------------------------
    */
    Route::post('/likes', [LikeController::class, 'store']);
    Route::delete('/likes/{postId}', [LikeController::class, 'destroy']);

    /*
    |-------------------------
    | FOLLOWS
    |-------------------------
    */
    Route::post('/follow/{id}', [FollowController::class, 'follow']);
    Route::delete('/follow/{id}', [FollowController::class, 'unfollow']);

    /*
    |-------------------------
    | CHAT / MENSAJES
    |-------------------------
    */
    Route::post('/chat/start/{userId}', [ChatController::class, 'startConversation']);
    Route::post('/chat/send', [ChatController::class, 'sendMessage']);
    Route::get('/chat/{conversationId}', [ChatController::class, 'getMessages']);
    Route::get('/chat', [ChatController::class, 'myConversations']);

});
