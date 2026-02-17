CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TABLE IF NOT EXISTS profile (
  id UUID DEFAULT auth.uid() PRIMARY KEY UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE,
  display_name TEXT DEFAULT null,
  avatar_url TEXT DEFAULT null,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE profile ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can view own profile" ON profile FOR SELECT TO authenticated USING (id = (select auth.uid()));

CREATE POLICY "Users can insert own profile" ON profile FOR INSERT TO authenticated WITH CHECK (id = (select auth.uid()));

CREATE POLICY "Users can update own profile" ON profile FOR UPDATE TO authenticated USING (id = (select auth.uid())) WITH CHECK (id = (select auth.uid()));

CREATE INDEX idx_profile_id ON profile (id);

CREATE TRIGGER trg_profile_updated_at BEFORE UPDATE ON profile FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS bookmark (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE,
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  url TEXT NOT NULL DEFAULT '',
  title TEXT NOT NULL DEFAULT '',
  description TEXT DEFAULT null,
  is_starred BOOLEAN NOT NULL DEFAULT false,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE bookmark ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own bookmarks" ON bookmark FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE POLICY "Users can insert own bookmarks" ON bookmark FOR INSERT TO authenticated WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can update own bookmarks" ON bookmark FOR UPDATE TO authenticated USING (user_id = (select auth.uid())) WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can delete own bookmarks" ON bookmark FOR DELETE TO authenticated USING (user_id = (select auth.uid()));

CREATE INDEX idx_bookmark_user_id ON bookmark (user_id);

CREATE TRIGGER trg_bookmark_updated_at BEFORE UPDATE ON bookmark FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS tag (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE,
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL DEFAULT '',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE tag ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own tags" ON tag FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE POLICY "Users can insert own tags" ON tag FOR INSERT TO authenticated WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can update own tags" ON tag FOR UPDATE TO authenticated USING (user_id = (select auth.uid())) WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can delete own tags" ON tag FOR DELETE TO authenticated USING (user_id = (select auth.uid()));

CREATE INDEX idx_tag_user_id ON tag (user_id);

CREATE TRIGGER trg_tag_updated_at BEFORE UPDATE ON tag FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TABLE IF NOT EXISTS bookmark_tag (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY UNIQUE,
  bookmark_id UUID NOT NULL DEFAULT null REFERENCES bookmark(id) ON DELETE CASCADE,
  tag_id UUID NOT NULL DEFAULT null REFERENCES tag(id) ON DELETE CASCADE,
  user_id UUID NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE bookmark_tag ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can read own bookmark-tag links" ON bookmark_tag FOR SELECT TO authenticated USING (user_id = (select auth.uid()));

CREATE POLICY "Users can insert own bookmark-tag links" ON bookmark_tag FOR INSERT TO authenticated WITH CHECK (user_id = (select auth.uid()));

CREATE POLICY "Users can delete own bookmark-tag links" ON bookmark_tag FOR DELETE TO authenticated USING (user_id = (select auth.uid()));

CREATE INDEX idx_bookmark_tag_bookmark_id ON bookmark_tag (bookmark_id);

CREATE INDEX idx_bookmark_tag_tag_id ON bookmark_tag (tag_id);

CREATE INDEX idx_bookmark_tag_user_id ON bookmark_tag (user_id);

CREATE TRIGGER trg_bookmark_tag_updated_at BEFORE UPDATE ON bookmark_tag FOR EACH ROW EXECUTE FUNCTION update_updated_at();