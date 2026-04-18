export default function Home() {
  return (
    <main className="flex min-h-screen flex-col items-center justify-center gap-4 bg-zinc-50 p-8 dark:bg-black">
      <h1 className="bg-gradient-to-r from-indigo-500 via-purple-500 to-pink-500 bg-clip-text text-4xl font-semibold tracking-tight text-transparent">
        Hello, world
      </h1>
      <p className="text-sm text-zinc-600 dark:text-zinc-400">
        conductor-demo · Next.js
      </p>
    </main>
  );
}
