demo_screen();
if (global.demo_go >= 0)
{
    page.destroy();
    global.demo_page = global.demo_go;
    global.demo_go = -1;
    page_time = 0;
    page = global.demo_pages[global.demo_page].make();
}
if (global.demo_hold > current_time) return;    // a browser is being photographed
page_time += delta_time / 1000000;
page.update();
// a page that never gets to its end must not stop the autotest
if (global.autotest && page_time > (global.demo_page == 3 ? 5400 : 1800))
{
    check(global.demo_pages[global.demo_page].title + " ends in time", false);
    demo_next();
}
