"""Django-style migration: add user_profile table"""
from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ("users", "0002_alter_user_email"),
    ]

    operations = [
        migrations.CreateModel(
            name="UserProfile",
            fields=[
                ("id", models.BigAutoField(primary_key=True)),
                ("user", models.OneToOneField(
                    "users.User",
                    on_delete=models.CASCADE,
                    related_name="profile",
                )),
                ("display_name", models.CharField(max_length=100)),
                ("avatar_url", models.URLField(blank=True)),
                ("timezone", models.CharField(max_length=64, default="UTC")),
                ("created_at", models.DateTimeField(auto_now_add=True)),
            ],
        ),
        migrations.AddIndex(
            model_name="userprofile",
            index=models.Index(fields=["display_name"], name="idx_profile_display"),
        ),
    ]
