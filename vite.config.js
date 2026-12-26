import { defineConfig, loadEnv } from 'vite';
import laravel from 'laravel-vite-plugin';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig(({ mode }) => {
    const env = loadEnv(mode, process.cwd(), '');
    const port = Number(env.VITE_PORT || 5173);
    const host = env.VITE_HMR_HOST || 'localhost';
    const webPort = Number(env.NGINX_PORT || 8080);
    const appUrl = new URL(env.APP_URL || `http://localhost:${webPort}`);

    return {
        server: {
            host: '0.0.0.0',
            port: 5173,
            strictPort: true,
            origin: `http://${host}:${port}`,
            cors: {
                origin: [appUrl.origin, `http://localhost:${webPort}`, `http://127.0.0.1:${webPort}`],
            },
            hmr: {
                host,
                protocol: 'ws',
                clientPort: port,
            },
        },
        plugins: [
            laravel({
                input: ['resources/css/app.css', 'resources/js/app.js'],
                refresh: true,
            }),
            tailwindcss(),
        ],
    };
});
