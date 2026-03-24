<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

#[Fillable(['name', 'email', 'password'])]
#[Hidden(['password', 'remember_token'])]
class User extends Authenticatable
{
    protected $fillable = [
        'username',
        'name',
        'email',
        'mobile',
        'password',
        'birthdate',
        'bio',
        'avatar'
    ];

    protected $hidden = [
        'password'
    ];

    public function likes()
{
    return $this->hasMany(Like::class);
}
}
