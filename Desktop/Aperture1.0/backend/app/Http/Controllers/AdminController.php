<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Post;
use Illuminate\Http\Request;

class AdminController extends Controller
{
    private function isAdmin()
    {
        $user = auth('api')->user();
        return $user && (int) $user->usr_type === 2;
    }

    public function getUsers()
    {
        if (!$this->isAdmin()) {
            return response()->json(['error' => 'Unauthorized. Admin access only.'], 403);
        }

        $users = User::orderBy('created_at', 'desc')->get();
        return response()->json($users);
    }

    public function getPosts()
    {
        if (!$this->isAdmin()) {
            return response()->json(['error' => 'Unauthorized. Admin access only.'], 403);
        }

        $posts = Post::with('user')->orderBy('created_at', 'desc')->get();
        return response()->json($posts);
    }

    public function getStats()
    {
        if (!$this->isAdmin()) {
            return response()->json(['error' => 'Unauthorized. Admin access only.'], 403);
        }

        $totalUsers = User::count();
        $totalPosts = Post::count();

        return response()->json([
            'total_users' => $totalUsers,
            'total_posts' => $totalPosts
        ]);
    }

    public function getUser($id)
    {
        if (!$this->isAdmin()) {
            return response()->json(['error' => 'Unauthorized. Admin access only.'], 403);
        }

        $user = User::findOrFail($id);
        return response()->json($user);
    }

    public function updateUser(Request $request, $id)
    {
        if (!$this->isAdmin()) {
            return response()->json(['error' => 'Unauthorized. Admin access only.'], 403);
        }

        $user = User::findOrFail($id);

        $request->validate([
            'username' => 'required|string|max:255|unique:users,username,' . $id,
            'email' => 'nullable|email|max:255|unique:users,email,' . $id,
            'name' => 'nullable|string|max:255',
            'mobile' => 'nullable|string|max:20',
            'birthdate' => 'nullable|date',
            'bio' => 'nullable|string|max:100',
            'usr_type' => 'nullable|integer',
            'usr_status' => 'nullable|integer',
        ]);

        $user->update($request->only([
            'username', 'email', 'name', 'mobile', 'birthdate', 'bio', 'usr_type', 'usr_status'
        ]));

        return response()->json($user);
    }

    public function deletePost($id)
    {
        if (!$this->isAdmin()) {
            return response()->json(['error' => 'Unauthorized. Admin access only.'], 403);
        }

        $post = Post::findOrFail($id);
        $post->delete();

        return response()->json(['message' => 'Post deleted successfully']);
    }
}
