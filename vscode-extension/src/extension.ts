import * as vscode from 'vscode';
import * as path from 'path';
import * as cp from 'child_process';
import { promisify } from 'util';
import * as fs from 'fs';

const execAsync = promisify(cp.exec);

interface McpServerDefinition extends vscode.McpStdioServerDefinition {
    readonly id: string;
    readonly label: string;
}

export function activate(context: vscode.ExtensionContext) {
    console.log('Code2Doce MCP extension is now active!');

    // 注册 MCP 服务器定义提供者
    const mcpProvider = new Code2DoceMcpProvider(context);
    context.subscriptions.push(
        vscode.lm.registerMcpServerDefinitionProvider('code2doce.mcp-server', mcpProvider)
    );

    // 注册命令
    context.subscriptions.push(
        vscode.commands.registerCommand('code2doce.installDependencies', async () => {
            await installDependencies(context);
        })
    );

    context.subscriptions.push(
        vscode.commands.registerCommand('code2doce.enableMcpServer', async () => {
            await vscode.workspace.getConfiguration('code2doce.mcp').update('enabled', true, vscode.ConfigurationTarget.Global);
            vscode.window.showInformationMessage('Code2Doce MCP Server enabled! Reload window to apply changes.');
            mcpProvider.refresh();
        })
    );

    context.subscriptions.push(
        vscode.commands.registerCommand('code2doce.disableMcpServer', async () => {
            await vscode.workspace.getConfiguration('code2doce.mcp').update('enabled', false, vscode.ConfigurationTarget.Global);
            vscode.window.showInformationMessage('Code2Doce MCP Server disabled! Reload window to apply changes.');
            mcpProvider.refresh();
        })
    );

    context.subscriptions.push(
        vscode.commands.registerCommand('code2doce.checkStatus', async () => {
            await checkMcpStatus(context);
        })
    );

    context.subscriptions.push(
        vscode.commands.registerCommand('code2doce.setupServer', async () => {
            await setupServer(context);
        })
    );

    context.subscriptions.push(
        vscode.commands.registerCommand('code2doce.configureServerPath', async () => {
            await configureServerPath(context);
        })
    );

    // 创建树视图提供者
    const treeDataProvider = new McpServerTreeProvider(context);
    context.subscriptions.push(
        vscode.window.createTreeView('code2doce.mcpServerView', {
            treeDataProvider: treeDataProvider
        })
    );

    // 首次激活时检查依赖
    checkAndPromptInstall(context);
}

class Code2DoceMcpProvider implements vscode.McpServerDefinitionProvider<McpServerDefinition> {
    private _onDidChange = new vscode.EventEmitter<void>();
    readonly onDidChangeMcpServerDefinitions = this._onDidChange.event;

    constructor(private context: vscode.ExtensionContext) {}

    refresh() {
        this._onDidChange.fire();
    }

    async provideMcpServerDefinitions(token: vscode.CancellationToken): Promise<McpServerDefinition[]> {
        const config = vscode.workspace.getConfiguration('code2doce.mcp');
        const enabled = config.get<boolean>('enabled', true);

        if (!enabled) {
            return [];
        }

        const code2docePath = await getCode2DocePath(this.context);
        if (!code2docePath) {
            return [];
        }

        const pythonPath = await getPythonPath(config, code2docePath);
        const mcpServerPath = path.join(code2docePath, 'mcp_server.py');

        return [{
            id: 'code2doce',
            label: 'Code2Doce - SCL Documentation Tools',
            command: pythonPath,
            args: [mcpServerPath],
            cwd: vscode.Uri.file(code2docePath),
            env: {
                PYTHONPATH: code2docePath
            }
        }];
    }

    async resolveMcpServerDefinition(
        server: McpServerDefinition,
        token: vscode.CancellationToken
    ): Promise<McpServerDefinition> {
        return server;
    }
}

class McpServerTreeProvider implements vscode.TreeDataProvider<TreeItem> {
    private _onDidChangeTreeData = new vscode.EventEmitter<TreeItem | undefined | null | void>();
    readonly onDidChangeTreeData = this._onDidChangeTreeData.event;

    constructor(private context: vscode.ExtensionContext) {}

    refresh(): void {
        this._onDidChangeTreeData.fire();
    }

    getTreeItem(element: TreeItem): vscode.TreeItem {
        return element;
    }

    async getChildren(element?: TreeItem): Promise<TreeItem[]> {
        if (!element) {
            // 根节点
            const config = vscode.workspace.getConfiguration('code2doce.mcp');
            const enabled = config.get<boolean>('enabled', true);
            
            const items: TreeItem[] = [];
            
            // 状态项
            items.push(new TreeItem(
                enabled ? '✅ MCP Server Enabled' : '⚪ MCP Server Disabled',
                vscode.TreeItemCollapsibleState.None,
                {
                    command: enabled ? 'code2doce.disableMcpServer' : 'code2doce.enableMcpServer',
                    title: enabled ? 'Disable' : 'Enable',
                    arguments: []
                }
            ));

            // 依赖检查
            const depsInstalled = await checkDependencies(this.context);
            items.push(new TreeItem(
                depsInstalled ? '✅ Dependencies Installed' : '⚠️ Dependencies Missing',
                vscode.TreeItemCollapsibleState.None,
                depsInstalled ? undefined : {
                    command: 'code2doce.installDependencies',
                    title: 'Install',
                    arguments: []
                }
            ));

            // 工具列表
            items.push(new TreeItem(
                '🛠️ Available Tools',
                vscode.TreeItemCollapsibleState.Collapsed
            ));

            return items;
        } else if (element.label === '🛠️ Available Tools') {
            // 子节点 - 工具列表
            return [
                new TreeItem('📊 Render Mermaid Diagrams', vscode.TreeItemCollapsibleState.None),
                new TreeItem('📄 Generate PDF Documents', vscode.TreeItemCollapsibleState.None),
                new TreeItem('🔍 Analyze SCL Code', vscode.TreeItemCollapsibleState.None),
                new TreeItem('📁 List Library Files', vscode.TreeItemCollapsibleState.None),
                new TreeItem('📝 Create Documentation', vscode.TreeItemCollapsibleState.None)
            ];
        }

        return [];
    }
}

class TreeItem extends vscode.TreeItem {
    constructor(
        label: string,
        collapsibleState: vscode.TreeItemCollapsibleState,
        command?: vscode.Command
    ) {
        super(label, collapsibleState);
        this.command = command;
    }
}

async function getCode2DocePath(context: vscode.ExtensionContext): Promise<string | undefined> {
    const config = vscode.workspace.getConfiguration('code2doce.mcp');
    const installLocation = config.get<string>('installLocation', 'extension');
    const customPath = config.get<string>('serverPath', '');

    // 1. 如果用户指定了自定义路径，使用它
    if (customPath && await fileExists(path.join(customPath, 'mcp_server.py'))) {
        return customPath;
    }

    // 2. 检查当前工作区
    const workspaceFolders = vscode.workspace.workspaceFolders;
    if (workspaceFolders) {
        for (const folder of workspaceFolders) {
            const mcpServerPath = path.join(folder.uri.fsPath, 'mcp_server.py');
            if (await fileExists(mcpServerPath)) {
                return folder.uri.fsPath;
            }
        }
    }

    // 3. 使用扩展内嵌的服务器
    if (installLocation === 'extension') {
        const extensionDataPath = context.globalStorageUri.fsPath;
        const embeddedServerPath = path.join(extensionDataPath, 'code2doce-server');
        
        // 检查是否已经设置了内嵌服务器
        const mcpServerPath = path.join(embeddedServerPath, 'mcp_server.py');
        if (await fileExists(mcpServerPath)) {
            return embeddedServerPath;
        }

        // 如果不存在，从扩展资源复制
        await setupEmbeddedServer(context, embeddedServerPath);
        return embeddedServerPath;
    }

    // 4. 检查全局位置 (用户主目录)
    if (installLocation === 'global') {
        const os = require('os');
        const globalPath = path.join(os.homedir(), '.code2doce');
        if (await fileExists(path.join(globalPath, 'mcp_server.py'))) {
            return globalPath;
        }
    }

    return undefined;
}

async function setupEmbeddedServer(context: vscode.ExtensionContext, targetPath: string): Promise<void> {
    const resourcesPath = path.join(context.extensionPath, 'resources');
    
    // 创建目标目录
    await vscode.workspace.fs.createDirectory(vscode.Uri.file(targetPath));
    
    // 复制文件
    const filesToCopy = ['mcp_server.py', 'requirements-mcp.txt'];
    for (const file of filesToCopy) {
        const sourcePath = path.join(resourcesPath, file);
        const targetFilePath = path.join(targetPath, file);
        if (await fileExists(sourcePath)) {
            await vscode.workspace.fs.copy(
                vscode.Uri.file(sourcePath),
                vscode.Uri.file(targetFilePath),
                { overwrite: true }
            );
        }
    }
    
    // 复制目录
    const dirsToCopy = ['Builder', 'library'];
    for (const dir of dirsToCopy) {
        const sourcePath = path.join(resourcesPath, dir);
        const targetDirPath = path.join(targetPath, dir);
        if (await fileExists(sourcePath)) {
            await vscode.workspace.fs.copy(
                vscode.Uri.file(sourcePath),
                vscode.Uri.file(targetDirPath),
                { overwrite: true }
            );
        }
    }
}

async function getPythonPath(config: vscode.WorkspaceConfiguration, projectPath: string): Promise<string> {
    const customPath = config.get<string>('pythonPath');
    if (customPath) {
        return customPath;
    }

    // 尝试使用 Python 扩展
    const pythonExt = vscode.extensions.getExtension('ms-python.python');
    if (pythonExt) {
        await pythonExt.activate();
        const pythonApi = pythonExt.exports;
        if (pythonApi && pythonApi.settings) {
            const pythonPath = pythonApi.settings.getExecutionDetails?.(vscode.Uri.file(projectPath))?.execCommand?.[0];
            if (pythonPath) {
                return pythonPath;
            }
        }
    }

    // 默认使用 python
    return 'python';
}

async function fileExists(filePath: string): Promise<boolean> {
    try {
        await vscode.workspace.fs.stat(vscode.Uri.file(filePath));
        return true;
    } catch {
        return false;
    }
}

async function checkDependencies(context: vscode.ExtensionContext): Promise<boolean> {
    try {
        const code2docePath = await getCode2DocePath(context);
        if (!code2docePath) {
            return false;
        }

        const config = vscode.workspace.getConfiguration('code2doce.mcp');
        const pythonPath = await getPythonPath(config, code2docePath);

        // 检查 mcp, playwright 等依赖
        const { stdout } = await execAsync(`"${pythonPath}" -c "import mcp, playwright, requests, PIL; print('OK')"`);
        return stdout.trim() === 'OK';
    } catch {
        return false;
    }
}

async function installDependencies(context: vscode.ExtensionContext): Promise<void> {
    const code2docePath = await getCode2DocePath(context);
    if (!code2docePath) {
        vscode.window.showErrorMessage('Code2Doce server path not configured. Please run "Setup Server" first.');
        return;
    }

    const requirementsPath = path.join(code2docePath, 'requirements-mcp.txt');
    if (!await fileExists(requirementsPath)) {
        vscode.window.showErrorMessage('requirements-mcp.txt not found');
        return;
    }

    const config = vscode.workspace.getConfiguration('code2doce.mcp');
    const pythonPath = await getPythonPath(config, code2docePath);

    await vscode.window.withProgress({
        location: vscode.ProgressLocation.Notification,
        title: "Installing Code2Doce MCP Dependencies",
        cancellable: false
    }, async (progress) => {
        try {
            progress.report({ message: "Installing Python packages..." });
            await execAsync(`"${pythonPath}" -m pip install -r "${requirementsPath}"`, {
                cwd: code2docePath
            });

            progress.report({ message: "Installing Playwright browsers..." });
            await execAsync(`"${pythonPath}" -m playwright install chromium`, {
                cwd: code2docePath
            });

            vscode.window.showInformationMessage('✅ Code2Doce MCP dependencies installed successfully!');
        } catch (error: any) {
            vscode.window.showErrorMessage(`Failed to install dependencies: ${error.message}`);
        }
    });
}

async function checkMcpStatus(context: vscode.ExtensionContext): Promise<void> {
    const config = vscode.workspace.getConfiguration('code2doce.mcp');
    const enabled = config.get<boolean>('enabled', true);
    const depsInstalled = await checkDependencies(context);

    const status = `
Code2Doce MCP Server Status:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔧 Server: ${enabled ? '✅ Enabled' : '⚪ Disabled'}
📦 Dependencies: ${depsInstalled ? '✅ Installed' : '⚠️ Missing'}

${!depsInstalled ? '💡 Run "Code2Doce: Install MCP Dependencies" to install missing packages.' : ''}
    `.trim();

    vscode.window.showInformationMessage(status, { modal: true });
}

async function setupServer(context: vscode.ExtensionContext): Promise<void> {
    const config = vscode.workspace.getConfiguration('code2doce.mcp');
    const currentLocation = config.get<string>('installLocation', 'extension');
    
    const choice = await vscode.window.showQuickPick([
        {
            label: '📦 Extension Directory',
            description: 'Install server files in extension data directory (recommended)',
            value: 'extension'
        },
        {
            label: '🌐 Global Directory',
            description: 'Install in user home directory (~/.code2doce)',
            value: 'global'
        },
        {
            label: '📁 Custom Directory',
            description: 'Choose a custom location',
            value: 'custom'
        }
    ], {
        placeHolder: 'Choose where to setup Code2Doce MCP server',
        ignoreFocusOut: true
    });

    if (!choice) {
        return;
    }

    await config.update('installLocation', choice.value, vscode.ConfigurationTarget.Global);

    if (choice.value === 'custom') {
        await configureServerPath(context);
    } else {
        // 清除自定义路径
        await config.update('serverPath', '', vscode.ConfigurationTarget.Global);
        
        // 设置服务器
        const serverPath = await getCode2DocePath(context);
        if (serverPath) {
            vscode.window.showInformationMessage(`✅ Code2Doce server setup at: ${serverPath}`);
        }
    }
}

async function configureServerPath(context: vscode.ExtensionContext): Promise<void> {
    const options: vscode.OpenDialogOptions = {
        canSelectMany: false,
        canSelectFolders: true,
        canSelectFiles: false,
        openLabel: 'Select Code2Doce Directory'
    };

    const folderUri = await vscode.window.showOpenDialog(options);
    if (!folderUri || folderUri.length === 0) {
        return;
    }

    const selectedPath = folderUri[0].fsPath;
    const config = vscode.workspace.getConfiguration('code2doce.mcp');
    
    // 检查选择的目录是否包含 mcp_server.py
    const mcpServerPath = path.join(selectedPath, 'mcp_server.py');
    if (await fileExists(mcpServerPath)) {
        await config.update('serverPath', selectedPath, vscode.ConfigurationTarget.Global);
        await config.update('installLocation', 'custom', vscode.ConfigurationTarget.Global);
        vscode.window.showInformationMessage(`✅ Code2Doce server path configured: ${selectedPath}`);
    } else {
        // 询问是否要复制服务器文件到选择的目录
        const choice = await vscode.window.showWarningMessage(
            `The selected directory doesn't contain mcp_server.py. Would you like to copy Code2Doce server files there?`,
            'Yes', 'No'
        );
        
        if (choice === 'Yes') {
            await setupEmbeddedServer(context, selectedPath);
            await config.update('serverPath', selectedPath, vscode.ConfigurationTarget.Global);
            await config.update('installLocation', 'custom', vscode.ConfigurationTarget.Global);
            vscode.window.showInformationMessage(`✅ Code2Doce server files copied to: ${selectedPath}`);
        }
    }
}

async function checkAndPromptInstall(context: vscode.ExtensionContext): Promise<void> {
    const config = vscode.workspace.getConfiguration('code2doce.mcp');
    const autoInstall = config.get<boolean>('autoInstall', true);
    
    if (!autoInstall) {
        return;
    }

    const serverPath = await getCode2DocePath(context);
    if (!serverPath) {
        const choice = await vscode.window.showInformationMessage(
            'Code2Doce MCP server is not configured. Would you like to set it up now?',
            'Setup Server',
            'Not Now',
            "Don't Ask Again"
        );

        if (choice === 'Setup Server') {
            await setupServer(context);
        } else if (choice === "Don't Ask Again") {
            await config.update('autoInstall', false, vscode.ConfigurationTarget.Global);
        }
        return;
    }

    const depsInstalled = await checkDependencies(context);
    if (!depsInstalled) {
        const choice = await vscode.window.showInformationMessage(
            'Code2Doce MCP dependencies are not installed. Would you like to install them now?',
            'Install',
            'Not Now',
            "Don't Ask Again"
        );

        if (choice === 'Install') {
            await installDependencies(context);
        } else if (choice === "Don't Ask Again") {
            await config.update('autoInstall', false, vscode.ConfigurationTarget.Global);
        }
    }
}

export function deactivate() {}
