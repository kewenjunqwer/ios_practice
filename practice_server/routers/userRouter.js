const { error } = require('console');
const Router = require('koa-router');
const fs = require("fs").promises
const path = require("path")
// const router = new Router();
const userRouter = new Router({
    prefix: "/api"
})

function Res(code, data, message) {
    return { code, data, message }
}

// 请求登陆
userRouter.post("/login", async (ctx, next) => {
    const userInfo = ctx.request.body
    console.log(userInfo)
    const { account, password } = userInfo
    const userData = await fs.readFile(path.join(__dirname, '../data.json'), 'utf-8');
    const users = JSON.parse(userData).users;
    let user = users.filter(item => item.account === account && item.password === password)?.[0]
    if (user) {
        ctx.body = Res(0, { user }, "登陆成功")
    } else {
        ctx.body = Res(-1, {}, "账户有误，请校验成功后再进行登陆")
    }
})

// 注册新用户
userRouter.post("/register", async (ctx, next) => {
    const { account, password } = ctx.request.body
    if (!account || !password) {
        ctx.body = Res(-1, {}, "账号和密码不能为空")
        return
    }
    const userData = await fs.readFile(path.join(__dirname, '../data.json'), 'utf-8');
    const data = JSON.parse(userData);
    const users = data.users;
    // 检查账号是否已存在
    const existingUser = users.find(item => item.account === account)
    if (existingUser) {
        ctx.body = Res(-1, {}, "账号已存在")
        return
    }
    // 生成新 userId
    const maxId = users.reduce((max, user) => Math.max(max, parseInt(user.userId) || 0), 0)
    const newUser = {
        userId: String(maxId + 1),
        account: account,
        password: password
    }
    data.users.push(newUser)
    const jsonData = JSON.stringify(data, null, 4)
    try {
        await fs.writeFile(path.join(__dirname, '../data.json'), jsonData, "utf-8")
        ctx.body = Res(0, { user: newUser }, "注册成功")
    } catch (err) {
        ctx.body = Res(-1, {}, "注册失败，请重试")
    }
})

// 修改密码
userRouter.post("/changepwd", async (ctx, next) => {
    const { userId, password, newPassword } = ctx.request.body
    const data = await fs.readFile(path.join(__dirname, './data.json'), 'utf-8');
    const users = JSON.parse(data).users;
    const newUsers = users.map(item => {
        if (item.userId === userId) {
            if (password === item.password) {
                item.password = newPassword
                return item
            }
        } else {
            return item
        }
    })
    data.users = newUsers
    const jsonData = JSON.stringify(jsonData)
    fs.writeFile(path.join(__dirname, '../data.json'), jsonData, "utf-8", (error) => {
        if (error) {
            ctx.body = Res(-1, null, "写入文件出错啦")
        } else {
            ctx.body = Res(0, null, "修改密码成功")
        }
    })
    if (user) {
        ctx.body = Res(0, { user }, "登陆成功")
    } else {
        ctx.body = Res(-1, {}, "账户有误，请校验成功后再进行登陆")
    }
})




module.exports = {
    userRouter
} 